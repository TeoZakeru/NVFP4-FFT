module fp32_adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output reg  [31:0] result
);

    // ----------------------------
    // Decompose inputs
    // ----------------------------
    wire sign_a = a[31];
    wire sign_b = b[31];
    wire [7:0] exp_a = a[30:23];
    wire [7:0] exp_b = b[30:23];
    wire [22:0] frac_a = a[22:0];
    wire [22:0] frac_b = b[22:0];

    // ----------------------------
    // Special cases
    // ----------------------------
    wire a_is_zero = (exp_a == 0) && (frac_a == 0);
    wire b_is_zero = (exp_b == 0) && (frac_b == 0);
    wire a_is_inf  = (exp_a == 8'hFF) && (frac_a == 0);
    wire b_is_inf  = (exp_b == 8'hFF) && (frac_b == 0);
    wire a_is_nan  = (exp_a == 8'hFF) && (frac_a != 0);
    wire b_is_nan  = (exp_b == 8'hFF) && (frac_b != 0);

    // ----------------------------
    // Mantissas with hidden bit
    // ----------------------------
    wire [24:0] mant_a = (exp_a == 0) ? {1'b0, frac_a, 1'b0} :
                                        {1'b1, frac_a, 1'b0};
    wire [24:0] mant_b = (exp_b == 0) ? {1'b0, frac_b, 1'b0} :
                                        {1'b1, frac_b, 1'b0};

    // ----------------------------
    // Exponent alignment
    // ----------------------------
    reg [7:0] exp_big, exp_diff;
    reg [24:0] mant_big, mant_small;
    reg sign_big, sign_small;

    always @(*) begin
        if (exp_a >= exp_b) begin
            exp_big    = exp_a;
            exp_diff   = exp_a - exp_b;
            mant_big   = mant_a;
            mant_small = mant_b;
            sign_big   = sign_a;
            sign_small = sign_b;
        end else begin
            exp_big    = exp_b;
            exp_diff   = exp_b - exp_a;
            mant_big   = mant_b;
            mant_small = mant_a;
            sign_big   = sign_b;
            sign_small = sign_a;
        end
    end

    wire [26:0] mant_big_ext   = {mant_big, 2'b00};
    wire [26:0] mant_small_ext =
        (exp_diff > 26) ? 27'd0 : ({mant_small, 2'b00} >> exp_diff);

    // ----------------------------
    // Add/Sub mantissas
    // ----------------------------
    reg [27:0] mant_sum;
    reg sign_res;

    always @(*) begin
        if (sign_big == sign_small) begin
            mant_sum = mant_big_ext + mant_small_ext;
            sign_res = sign_big;
        end else if (mant_big_ext >= mant_small_ext) begin
            mant_sum = mant_big_ext - mant_small_ext;
            sign_res = sign_big;
        end else begin
            mant_sum = mant_small_ext - mant_big_ext;
            sign_res = sign_small;
        end
    end

    // ----------------------------
    // Normalization (synthesizable)
    // ----------------------------
    reg [7:0] exp_norm;
    reg [26:0] mant_norm;
    integer i;

    always @(*) begin
        exp_norm  = exp_big;
        mant_norm = mant_sum[26:0];

        // Carry normalization
        if (mant_sum[27]) begin
            mant_norm = mant_sum[27:1];
            exp_norm  = exp_big + 1;
        end else begin
            // Leading zero count (bounded)
            for (i = 0; i < 26; i = i + 1) begin
                if (mant_norm[26] == 0 && exp_norm > 0) begin
                    mant_norm = mant_norm << 1;
                    exp_norm  = exp_norm - 1;
                end
            end
        end
    end

    // ----------------------------
    // Rounding (round-to-nearest-even)
    // ----------------------------
    wire guard  = mant_norm[2];
    wire round  = mant_norm[1];
    wire sticky = mant_norm[0];
    wire lsb    = mant_norm[3];

    wire round_up = guard && (round || sticky || lsb);

    wire [24:0] mant_round_ext = {1'b0, mant_norm[26:3]} + round_up;

    wire mant_ovf = mant_round_ext[24];

    wire [22:0] mant_final = mant_ovf ?
                             mant_round_ext[23:1] :
                             mant_round_ext[22:0];

    wire [7:0] exp_final = mant_ovf ? exp_norm + 1 : exp_norm;

    // ----------------------------
    // Assemble result
    // ----------------------------
    always @(*) begin
        if (a_is_nan || b_is_nan || (a_is_inf && b_is_inf && sign_a != sign_b))
            result = 32'h7FC00000; // NaN
        else if (a_is_inf)
            result = a;
        else if (b_is_inf)
            result = b;
        else if (a_is_zero)
            result = b;
        else if (b_is_zero)
            result = a;
        else
            result = {sign_res, exp_final, mant_final};
    end

endmodule

module fp32_multiplier(
    input  wire [31:0] a,
    input  wire [31:0] b,
    output reg  [31:0] y,
    output reg         flag_inf,
    output reg         flag_nan,
    output reg         flag_zero,
    output reg         flag_overflow,
    output reg         flag_underflow
);

    // Fields of FP32
    wire        sign_a = a[31];
    wire [7:0]  exp_a  = a[30:23];
    wire [22:0] frac_a = a[22:0];

    wire        sign_b = b[31];
    wire [7:0]  exp_b  = b[30:23];
    wire [22:0] frac_b = b[22:0];

    // Detect special cases for inputs
    wire a_is_zero = (exp_a == 8'd0) && (frac_a == 23'd0);
    wire b_is_zero = (exp_b == 8'd0) && (frac_b == 23'd0);

    wire a_is_inf  = (exp_a == 8'hFF) && (frac_a == 23'd0);
    wire b_is_inf  = (exp_b == 8'hFF) && (frac_b == 23'd0);

    wire a_is_nan  = (exp_a == 8'hFF) && (frac_a != 23'd0);
    wire b_is_nan  = (exp_b == 8'hFF) && (frac_b != 23'd0);

    // Detect denormals (subnormals)
    wire a_is_denorm = (exp_a == 8'd0) && (frac_a != 23'd0);
    wire b_is_denorm = (exp_b == 8'd0) && (frac_b != 23'd0);

    // Prepare mantissas with implicit leading 1 for normalized numbers.
    // For zero/denormals, IEEE uses exponent 0. For simplicity we treat
    // denormals as having no implicit 1 (i.e., leading 0).
    wire [23:0] mant_a = (exp_a == 8'd0) ? {1'b0, frac_a} : {1'b1, frac_a};
    wire [23:0] mant_b = (exp_b == 8'd0) ? {1'b0, frac_b} : {1'b1, frac_b};

    // Compute sign of result
    wire sign_res = sign_a ^ sign_b;

    // Mantissa product: 24 x 24 -> 48 bits
    wire [47:0] product48 = mant_a * mant_b;

    // Intermediate computation signals - declared outside always block for synthesis
    wire signed [10:0] eff_exp_a = a_is_denorm ? (11'sd1 - 11'sd127) : 
                                                 ($signed({3'b000, exp_a}) - 11'sd127);
    wire signed [10:0] eff_exp_b = b_is_denorm ? (11'sd1 - 11'sd127) : 
                                                 ($signed({3'b000, exp_b}) - 11'sd127);
    wire signed [10:0] exp_sum_unbiased = eff_exp_a + eff_exp_b;

    // Normalization analysis
    wire product_needs_shift = product48[47];
    wire [22:0] mant_prenorm = product_needs_shift ? product48[46:24] : product48[45:23];
    
    // Guard, Round, Sticky bits
    wire guard_bit = product_needs_shift ? product48[23] : product48[22];
    wire round_bit = product_needs_shift ? product48[22] : product48[21];
    wire sticky_bit = product_needs_shift ? (|product48[21:0]) : (|product48[20:0]);
    
    // Exponent after normalization
    wire signed [10:0] exp_after_norm = exp_sum_unbiased + (product_needs_shift ? 11'sd1 : 11'sd0);
    wire signed [10:0] final_exp_pre_round = exp_after_norm + 11'sd127;

    // Rounding logic
    wire lsb = mant_prenorm[0];
    wire round_up = guard_bit && (round_bit || sticky_bit || lsb);
    
    // Apply rounding to mantissa
    wire [23:0] mant_rounded = {1'b0, mant_prenorm} + (round_up ? 24'd1 : 24'd0);
    wire rounding_carry = mant_rounded[23];
    
    // Final mantissa and exponent after rounding
    wire [22:0] final_mant = rounding_carry ? mant_rounded[23:1] : mant_rounded[22:0];
    wire signed [10:0] final_exp = final_exp_pre_round + (rounding_carry ? 11'sd1 : 11'sd0);

    // Overflow and underflow detection
    wire overflow = (final_exp >= 11'sd255);
    wire underflow = (final_exp <= 11'sd0);

    always @* begin
        // Default outputs
        y = 32'h00000000;
        flag_inf = 1'b0;
        flag_nan = 1'b0;
        flag_zero = 1'b0;
        flag_overflow = 1'b0;
        flag_underflow = 1'b0;

        // Handle NaN propagation
        if (a_is_nan || b_is_nan) begin
            // Quiet NaN: set exponent=FF and set MSB of fraction
            y = {1'b0, 8'hFF, 1'b1, 22'd0};
            flag_nan = 1'b1;
        end
        // Handle Inf * 0 -> NaN
        else if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
            y = {1'b0, 8'hFF, 1'b1, 22'd0}; // NaN
            flag_nan = 1'b1;
        end
        // If either input is Inf, result is Inf with sign_res
        else if (a_is_inf || b_is_inf) begin
            y = {sign_res, 8'hFF, 23'd0};
            flag_inf = 1'b1;
        end
        // If either input is zero, result is zero (with sign)
        else if (a_is_zero || b_is_zero) begin
            y = {sign_res, 8'd0, 23'd0};
            flag_zero = 1'b1;
        end
        // Handle overflow
        else if (overflow) begin
            y = {sign_res, 8'hFF, 23'd0}; // Infinity
            flag_overflow = 1'b1;
            flag_inf = 1'b1;
        end
        // Handle underflow
        else if (underflow) begin
            y = {sign_res, 8'd0, 23'd0}; // Zero
            flag_underflow = 1'b1;
            flag_zero = 1'b1;
        end
        // Normal result
        else begin
            y = {sign_res, final_exp[7:0], final_mant};
        end
    end

endmodule