module fft8_using_4point#(
   parameter N = 32
)(
   input [N-1:0]    in0_r,
   input [N-1:0]    in0_i,
   input [N-1:0]    in1_r,
   input [N-1:0]    in1_i,
   input [N-1:0]    in2_r,
   input [N-1:0]    in2_i,
   input [N-1:0]    in3_r,
   input [N-1:0]    in3_i,
   input [N-1:0]    in4_r,
   input [N-1:0]    in4_i,
   input [N-1:0]    in5_r,
   input [N-1:0]    in5_i,
   input [N-1:0]    in6_r,
   input [N-1:0]    in6_i,
   input [N-1:0]    in7_r,
   input [N-1:0]    in7_i,

   output [N-1:0]     out0_r,
   output [N-1:0]     out0_i,
   output [N-1:0]     out1_r,
   output [N-1:0]     out1_i,
   output [N-1:0]     out2_r,
   output [N-1:0]     out2_i,
   output [N-1:0]     out3_r,
   output [N-1:0]     out3_i,
   output [N-1:0]     out4_r,
   output [N-1:0]     out4_i,
   output [N-1:0]     out5_r,
   output [N-1:0]     out5_i,
   output [N-1:0]     out6_r,
   output [N-1:0]     out6_i,
   output [N-1:0]     out7_r,
   output [N-1:0]     out7_i
);


// Instantiate two 4-point FFT modules
wire [N-1:0] fft4_even_out[3:0][1:0];
wire [N-1:0] fft4_odd_out[3:0][1:0];

fft4 #(.N(N)) fft4_even (
   .in0_r(in0_r), .in0_i(in0_i),
   .in1_r(in2_r), .in1_i(in2_i),
   .in2_r(in4_r), .in2_i(in4_i),
   .in3_r(in6_r), .in3_i(in6_i),
   .f4out0_r(fft4_even_out[0][0]), .f4out0_i(fft4_even_out[0][1]),
   .f4out1_r(fft4_even_out[1][0]), .f4out1_i(fft4_even_out[1][1]),
   .f4out2_r(fft4_even_out[2][0]), .f4out2_i(fft4_even_out[2][1]),
   .f4out3_r(fft4_even_out[3][0]), .f4out3_i(fft4_even_out[3][1])
);

fft4 #(.N(N)) fft4_odd (
   .in0_r(in1_r), .in0_i(in1_i),
   .in1_r(in3_r), .in1_i(in3_i),
   .in2_r(in5_r), .in2_i(in5_i),
   .in3_r(in7_r), .in3_i(in7_i),
   .f4out0_r(fft4_odd_out[0][0]), .f4out0_i(fft4_odd_out[0][1]),
   .f4out1_r(fft4_odd_out[1][0]), .f4out1_i(fft4_odd_out[1][1]),
   .f4out2_r(fft4_odd_out[2][0]), .f4out2_i(fft4_odd_out[2][1]),
   .f4out3_r(fft4_odd_out[3][0]), .f4out3_i(fft4_odd_out[3][1])
);

// Twiddle factors in 17-bit fixed-point format
wire [N-1:0] w0_real = 32'h3f800000;  // 1
wire [N-1:0] w0_imag = 32'h0;  // 0
wire [N-1:0] w1_real = 32'h3f350481;  // ? 0.7071
wire [N-1:0] w1_imag = 32'hbf350481;  // ? -0.7071
wire [N-1:0] w2_real = 32'h0;  // 0
wire [N-1:0] w2_imag = 32'hbf800000;  // -1
wire [N-1:0] w3_real = 32'hbf350481;  // ? -0.7071
wire [N-1:0] w3_imag = 32'hbf350481;  // ? -0.7071

// Final butterfly stage
butterfly2 #(N) butterfly0 (.in0_r(fft4_even_out[0][0]), .in0_i(fft4_even_out[0][1]), .in1_r(fft4_odd_out[0][0]), .in1_i(fft4_odd_out[0][1]), .twiddle_r(w0_real), .twiddle_i(w0_imag), .f2out0_r(out0_r), .f2out0_i(out0_i), .f2out1_r(out4_r), .f2out1_i(out4_i));
butterfly2 #(N) butterfly1 (.in0_r(fft4_even_out[1][0]), .in0_i(fft4_even_out[1][1]), .in1_r(fft4_odd_out[1][0]), .in1_i(fft4_odd_out[1][1]), .twiddle_r(w1_real), .twiddle_i(w1_imag), .f2out0_r(out1_r), .f2out0_i(out1_i), .f2out1_r(out5_r), .f2out1_i(out5_i));
butterfly2 #(N) butterfly2 (.in0_r(fft4_even_out[2][0]), .in0_i(fft4_even_out[2][1]), .in1_r(fft4_odd_out[2][0]), .in1_i(fft4_odd_out[2][1]), .twiddle_r(w2_real), .twiddle_i(w2_imag), .f2out0_r(out2_r), .f2out0_i(out2_i), .f2out1_r(out6_r), .f2out1_i(out6_i));
butterfly2 #(N) butterfly3 (.in0_r(fft4_even_out[3][0]), .in0_i(fft4_even_out[3][1]), .in1_r(fft4_odd_out[3][0]), .in1_i(fft4_odd_out[3][1]), .twiddle_r(w3_real), .twiddle_i(w3_imag), .f2out0_r(out3_r), .f2out0_i(out3_i), .f2out1_r(out7_r), .f2out1_i(out7_i));

endmodule