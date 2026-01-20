module ifft8_using_4point#(
    parameter N = 32
)(
    input [N-1:0]    in0_r, input [N-1:0]    in0_i,
    input [N-1:0]    in1_r, input [N-1:0]    in1_i,
    input [N-1:0]    in2_r, input [N-1:0]    in2_i,
    input [N-1:0]    in3_r, input [N-1:0]    in3_i,
    input [N-1:0]    in4_r, input [N-1:0]    in4_i,
    input [N-1:0]    in5_r, input [N-1:0]    in5_i,
    input [N-1:0]    in6_r, input [N-1:0]    in6_i,
    input [N-1:0]    in7_r, input [N-1:0]    in7_i,

    output [N-1:0]   out0_r, output [N-1:0]  out0_i,
    output [N-1:0]   out1_r, output [N-1:0]  out1_i,
    output [N-1:0]   out2_r, output [N-1:0]  out2_i,
    output [N-1:0]   out3_r, output [N-1:0]  out3_i,
    output [N-1:0]   out4_r, output [N-1:0]  out4_i,
    output [N-1:0]   out5_r, output [N-1:0]  out5_i,
    output [N-1:0]   out6_r, output [N-1:0]  out6_i,
    output [N-1:0]   out7_r, output [N-1:0]  out7_i
);

    // --------------------------------------------------
    // 4-point IFFT blocks (same FFT structure)
    // --------------------------------------------------
    wire [N-1:0] fft4_even_out[3:0][1:0];
    wire [N-1:0] fft4_odd_out [3:0][1:0];

    fft4 #(.N(N)) ifft4_even (
        .in0_r(in0_r), .in0_i(in0_i),
        .in1_r(in2_r), .in1_i(in2_i),
        .in2_r(in4_r), .in2_i(in4_i),
        .in3_r(in6_r), .in3_i(in6_i),
        .f4out0_r(fft4_even_out[0][0]), .f4out0_i(fft4_even_out[0][1]),
        .f4out1_r(fft4_even_out[1][0]), .f4out1_i(fft4_even_out[1][1]),
        .f4out2_r(fft4_even_out[2][0]), .f4out2_i(fft4_even_out[2][1]),
        .f4out3_r(fft4_even_out[3][0]), .f4out3_i(fft4_even_out[3][1])
    );

    fft4 #(.N(N)) ifft4_odd (
        .in0_r(in1_r), .in0_i(in1_i),
        .in1_r(in3_r), .in1_i(in3_i),
        .in2_r(in5_r), .in2_i(in5_i),
        .in3_r(in7_r), .in3_i(in7_i),
        .f4out0_r(fft4_odd_out[0][0]), .f4out0_i(fft4_odd_out[0][1]),
        .f4out1_r(fft4_odd_out[1][0]), .f4out1_i(fft4_odd_out[1][1]),
        .f4out2_r(fft4_odd_out[2][0]), .f4out2_i(fft4_odd_out[2][1]),
        .f4out3_r(fft4_odd_out[3][0]), .f4out3_i(fft4_odd_out[3][1])
    );

    // --------------------------------------------------
    // IFFT twiddles (positive imaginary)
    // --------------------------------------------------
    wire [N-1:0] w0_real = 32'h3f800000;  // 1
    wire [N-1:0] w0_imag = 32'h00000000;

    wire [N-1:0] w1_real = 32'h3f350481;  // +0.7071
    wire [N-1:0] w1_imag = 32'h3f350481;  // +0.7071

    wire [N-1:0] w2_real = 32'h00000000;
    wire [N-1:0] w2_imag = 32'h3f800000;  // +1

    wire [N-1:0] w3_real = 32'hbf350481;  // -0.7071
    wire [N-1:0] w3_imag = 32'h3f350481;  // +0.7071

    // --------------------------------------------------
    // Final butterflies
    // --------------------------------------------------
    wire [N-1:0] y_r[7:0], y_i[7:0];

    butterfly2 #(N) b0 (.in0_r(fft4_even_out[0][0]), .in0_i(fft4_even_out[0][1]),
                        .in1_r(fft4_odd_out[0][0]),  .in1_i(fft4_odd_out[0][1]),
                        .twiddle_r(w0_real), .twiddle_i(w0_imag),
                        .f2out0_r(y_r[0]), .f2out0_i(y_i[0]),
                        .f2out1_r(y_r[4]), .f2out1_i(y_i[4]));

    butterfly2 #(N) b1 (.in0_r(fft4_even_out[1][0]), .in0_i(fft4_even_out[1][1]),
                        .in1_r(fft4_odd_out[1][0]),  .in1_i(fft4_odd_out[1][1]),
                        .twiddle_r(w1_real), .twiddle_i(w1_imag),
                        .f2out0_r(y_r[1]), .f2out0_i(y_i[1]),
                        .f2out1_r(y_r[5]), .f2out1_i(y_i[5]));

    butterfly2 #(N) b2 (.in0_r(fft4_even_out[2][0]), .in0_i(fft4_even_out[2][1]),
                        .in1_r(fft4_odd_out[2][0]),  .in1_i(fft4_odd_out[2][1]),
                        .twiddle_r(w2_real), .twiddle_i(w2_imag),
                        .f2out0_r(y_r[2]), .f2out0_i(y_i[2]),
                        .f2out1_r(y_r[6]), .f2out1_i(y_i[6]));

    butterfly2 #(N) b3 (.in0_r(fft4_even_out[3][0]), .in0_i(fft4_even_out[3][1]),
                        .in1_r(fft4_odd_out[3][0]),  .in1_i(fft4_odd_out[3][1]),
                        .twiddle_r(w3_real), .twiddle_i(w3_imag),
                        .f2out0_r(y_r[3]), .f2out0_i(y_i[3]),
                        .f2out1_r(y_r[7]), .f2out1_i(y_i[7]));

    // --------------------------------------------------
    // Final scaling by 1/8
    // --------------------------------------------------
    wire [N-1:0] scale = 32'h3E000000; // 0.125

//    genvar i;
//    generate
//        for (i=0; i<8; i=i+1) begin
//            fp32_multiplier sr (.a(y_r[i]), .b(scale), .y({out0_r,out1_r,out2_r,out3_r,out4_r,out5_r,out6_r,out7_r}[i*N +: N]));
//            fp32_multiplier si (.a(y_i[i]), .b(scale), .y({out0_i,out1_i,out2_i,out3_i,out4_i,out5_i,out6_i,out7_i}[i*N +: N]));
//        end
//    endgenerate

wire [N-1:0] out_r_s[7:0];
wire [N-1:0] out_i_s[7:0];


assign out0_r = out_r_s[0];  assign out0_i = out_i_s[0];
assign out1_r = out_r_s[1];  assign out1_i = out_i_s[1];
assign out2_r = out_r_s[2];  assign out2_i = out_i_s[2];
assign out3_r = out_r_s[3];  assign out3_i = out_i_s[3];
assign out4_r = out_r_s[4];  assign out4_i = out_i_s[4];
assign out5_r = out_r_s[5];  assign out5_i = out_i_s[5];
assign out6_r = out_r_s[6];  assign out6_i = out_i_s[6];
assign out7_r = out_r_s[7];  assign out7_i = out_i_s[7];


    genvar i;
generate
    for (i=0; i<8; i=i+1) begin : SCALE
        fp32_multiplier sr (
            .a(y_r[i]),
            .b(scale),
            .y(out_r_s[i])
        );
        fp32_multiplier si (
            .a(y_i[i]),
            .b(scale),
            .y(out_i_s[i])
        );
    end
endgenerate


endmodule
