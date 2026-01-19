`timescale 1ns / 1ps

module fp4_adder (
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y,
    output reg        flag_inf,
    output reg        flag_nan,
    output reg        flag_zero,
    output reg        flag_overflow,
    output reg        flag_underflow
);

    // ----------------------------
    // Decompose inputs
    // ----------------------------
    wire sign_a = a[3];
    wire sign_b = b[3];
    wire [1:0] exp_a = a[2:1];
    wire [1:0] exp_b = b[2:1];
    wire frac_a = a[0];
    wire frac_b = b[0];

    // ----------------------------
    // Special cases
    // ----------------------------
    wire a_is_zero = (exp_a == 2'b00) && (frac_a == 1'b0);
    wire b_is_zero = (exp_b == 2'b00) && (frac_b == 1'b0);

    wire a_is_inf  = (exp_a == 2'b11) && (frac_a == 1'b0);
    wire b_is_inf  = (exp_b == 2'b11) && (frac_b == 1'b0);

    wire a_is_nan  = (exp_a == 2'b11) && (frac_a == 1'b1);
    wire b_is_nan  = (exp_b == 2'b11) && (frac_b == 1'b1);

    // --------------------
    // Build mantissas
    // --------------------
    wire [1:0] mant_a = (exp_a == 2'b00) ? {1'b1, frac_a} : {1'b1, frac_a};
    wire [1:0] mant_b = (exp_b == 2'b00) ? {1'b1, frac_b} : {1'b1, frac_b};

    // ----------------------------
    // Exponent alignment
    // ----------------------------
    wire signed [2:0] expa_unbias = (exp_a == 0) ? -1 : (exp_a - 1);
    wire signed [2:0] expb_unbias = (exp_b == 0) ? -1 : (exp_b - 1);

    // --------------------
    // Align exponents
    // --------------------
    reg signed [2:0] exp_big;
    reg [1:0] mant_big, mant_small;
    reg sign_big, sign_small;
    reg [1:0] shift;

    always @(*) begin
        if (expa_unbias >= expb_unbias) begin
            exp_big    = expa_unbias;
            shift      = expa_unbias - expb_unbias;
            mant_big   = mant_a;
            mant_small = mant_b;
            sign_big   = sign_a;
            sign_small = sign_b;
        end else begin
            exp_big    = expb_unbias;
            shift      = expb_unbias - expa_unbias;
            mant_big   = mant_b;
            mant_small = mant_a;
            sign_big   = sign_b;
            sign_small = sign_a;
        end
    end

    // Right shift small mantissa for alignment
    // excluding the bits reserved for special cases
    wire [2:0] mant_small_shifted =
        (shift >= 2) ? 3'b000 : {mant_small,1'b0} >> shift;

    wire [2:0] mant_big_ext = {mant_big,1'b0};

    // --------------------
    // Add / Sub mantissas
    // --------------------
    reg [3:0] mant_sum;
    reg sign_res;

    always @(*) begin
        if (sign_big == sign_small) begin
            mant_sum = mant_big_ext + mant_small_shifted;
            sign_res = sign_big;
        end else if (mant_big_ext >= mant_small_shifted) begin
            mant_sum = mant_big_ext - mant_small_shifted;
            sign_res = sign_big;
        end else begin
            mant_sum = mant_small_shifted - mant_big_ext;
            sign_res = sign_small;
        end
    end

    // --------------------
    // Normalize result
    // --------------------
    reg [1:0] mant_norm;
    reg signed [2:0] exp_norm;

    always @(*) begin
        exp_norm = exp_big;
        mant_norm = mant_sum[2:1];

        // If carry
        if (mant_sum[3]) begin
            mant_norm = mant_sum[3:2];
            exp_norm = exp_big + 1;
        end
        // If leading zero
        else if (mant_norm[1] == 0 && exp_norm > -1) begin
            mant_norm = mant_sum[1:0];
            exp_norm = exp_big - 1;
        end
    end

    // --------------------
    // Re-bias exponent
    // --------------------
    wire signed [2:0] exp_final = exp_norm + 1;

    // --------------------
    // Overflow / Underflow
    // --------------------
    wire overflow  = (exp_final >= 3);
    wire underflow = (exp_final <= 0);

    // --------------------
    // Assemble output
    // --------------------
    always @(*) begin
        // defaults
        y = 4'b0000;
        flag_inf = 0;
        flag_nan = 0;
        flag_zero = 0;
        flag_overflow = 0;
        flag_underflow = 0;

        if (a_is_nan || b_is_nan) begin
            y = 4'b0111; // NaN
            flag_nan = 1;
        end
        else if (a_is_inf && b_is_inf && (sign_a != sign_b)) begin
            y = 4'b0111; // Inf - Inf = NaN
            flag_nan = 1;
        end
        else if (a_is_inf) begin
            y = {sign_a,2'b11,1'b0};
            flag_inf = 1;
        end
        else if (b_is_inf) begin
            y = {sign_b,2'b11,1'b0};
            flag_inf = 1;
        end
        else if (a_is_zero) begin
            y = b;
            flag_zero = b_is_zero;
        end
        else if (b_is_zero) begin
            y = a;
            flag_zero = a_is_zero;
        end
        else if (overflow) begin
            y = {sign_res,2'b11,1'b0};
            flag_inf = 1;
            flag_overflow = 1;
        end
        else if (underflow) begin
            y = {sign_res,2'b00,1'b0};
            flag_zero = 1;
            flag_underflow = 1;
        end
        else begin
            y = {sign_res, exp_final[1:0], mant_norm[0]};
        end
    end

endmodule