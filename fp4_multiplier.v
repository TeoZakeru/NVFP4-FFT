`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/19/2026 05:27:16 PM
// Design Name: 
// Module Name: fp4_multiplier
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module fp4_multiplier(
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y,
    output reg         flag_inf,
    output reg         flag_nan,
    output reg         flag_zero,
    output reg         flag_overflow,
    output reg         flag_underflow
);

    // Fields of FP4
    wire        sign_a = a[3];
    wire [1:0]  exp_a  = a[2:1];
    wire frac_a = a[0];

    wire        sign_b = b[3];
    wire [1:0]  exp_b  = b[2:1];
    wire frac_b = b[0];

    // Detect special cases for inputs
    wire a_is_zero = (exp_a == 2'b00) && (frac_a == 1'b0);
    wire b_is_zero = (exp_b == 2'b00) && (frac_b == 1'b0);

    wire a_is_inf  = (exp_a == 2'b11) && (frac_a == 1'b0);
    wire b_is_inf  = (exp_b == 2'b11) && (frac_b == 1'b0);

    wire a_is_nan  = (exp_a == 2'b11) && (frac_a == 1'b1);
    wire b_is_nan  = (exp_b == 2'b11) && (frac_b == 1'b1);

    wire [1:0] mant_a = (exp_a == 2'b00) ? {1'b1, frac_a} : {1'b1, frac_a};
    wire [1:0] mant_b = (exp_b == 2'b00) ? {1'b1, frac_b} : {1'b1, frac_b};

    // Compute sign of result
    wire sign_res = sign_a ^ sign_b;

    // Mantissa product: 2 x 2 -> 4 bits
    wire [3:0] mant_prod = mant_a * mant_b;

    // ---- Add exponents (bias = 1) ----
    wire signed [3:0] exp_sum = (exp_a ? exp_a - 1 : -1) + (exp_b ? exp_b - 1 : -1);

    // Normalization analysis
    wire norm_shift = mant_prod[3]; 
    wire mant_norm  = norm_shift ? mant_prod[2] : mant_prod[1];
    wire signed [3:0] exp_norm = exp_sum + norm_shift;

    // ---- Re-bias exponent ----
    wire signed [3:0] exp_final = exp_norm + 1;

    // ---- Overflow / Underflow ----
    wire overflow  = (exp_final >= 3);
    wire underflow = (exp_final <= 0);

    always @(*) begin
        // defaults
        y = 4'b0000;
        flag_inf = 0;
        flag_nan = 0;
        flag_zero = 0;
        flag_overflow = 0;
        flag_underflow = 0;

        // ---- Special cases ----
        if (a_is_nan || b_is_nan) begin
            y = 4'b0111; // NaN
            flag_nan = 1;
        end
        else if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
            y = 4'b0111; // NaN
            flag_nan = 1;
        end
        else if (a_is_inf || b_is_inf) begin
            y = {sign_res, 2'b11, 1'b0};
            flag_inf = 1;
        end
        else if (a_is_zero || b_is_zero) begin
            y = {sign_res, 2'b00, 1'b0};
            flag_zero = 1;
        end
        else if (overflow) begin
            y = {sign_res, 2'b11, 1'b0};
            flag_inf = 1;
            flag_overflow = 1;
        end
        else if (underflow) begin
            y = {sign_res, 2'b00, 1'b0};
            flag_zero = 1;
            flag_underflow = 1;
        end
        else begin
            y = {sign_res, exp_final[1:0], mant_norm};
        end
    end

endmodule