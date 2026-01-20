module fft4 #(
    parameter N = 32
)(
    input  [N-1:0] in0_r,
    input  [N-1:0] in0_i,
    input  [N-1:0] in1_r,
    input  [N-1:0] in1_i,
    input  [N-1:0] in2_r,
    input  [N-1:0] in2_i,
    input  [N-1:0] in3_r,
    input  [N-1:0] in3_i,

    output [N-1:0] f4out0_r,
    output [N-1:0] f4out0_i,
    output [N-1:0] f4out1_r,
    output [N-1:0] f4out1_i,
    output [N-1:0] f4out2_r,
    output [N-1:0] f4out2_i,
    output [N-1:0] f4out3_r,
    output [N-1:0] f4out3_i
);



    wire [N-1:0] stage1_out0_r, stage1_out0_i, stage1_out1_r, stage1_out1_i;
    wire [N-1:0] stage1_out2_r, stage1_out2_i, stage1_out3_r, stage1_out3_i;

    wire [N-1:0] w1_real = 32'h3f800000;
    wire [N-1:0] w1_imag = 32'h0; 
    wire [N-1:0] w2_real = 32'h0; 
    wire [N-1:0] w2_imag = 32'hbf800000;

    butterfly2 #(N) butterfly_0 (
        .in0_r(in0_r),
        .in0_i(in0_i),
        .in1_r(in2_r),
        .in1_i(in2_i),

        .twiddle_r(w1_real),    
        .twiddle_i(w1_imag),

        .f2out0_r(stage1_out0_r),
        .f2out0_i(stage1_out0_i),
        .f2out1_r(stage1_out2_r),
        .f2out1_i(stage1_out2_i)
    );

    butterfly2 #(N) butterfly_1 (
        .in0_r(in1_r),
        .in0_i(in1_i),
        .in1_r(in3_r),
        .in1_i(in3_i),

        .twiddle_r(w1_real),    
        .twiddle_i(w1_imag),

        .f2out0_r(stage1_out1_r),
        .f2out0_i(stage1_out1_i),
        .f2out1_r(stage1_out3_r),
        .f2out1_i(stage1_out3_i)
    );


    butterfly2 #(N) butterfly_2 (
        .in0_r(stage1_out0_r),
        .in0_i(stage1_out0_i),
        .in1_r(stage1_out1_r),
        .in1_i(stage1_out1_i),

        .twiddle_r(w1_real),   
        .twiddle_i(w1_imag),

        .f2out0_r(f4out0_r),
        .f2out0_i(f4out0_i),
        .f2out1_r(f4out2_r),
        .f2out1_i(f4out2_i)
    );

    butterfly2 #(N) butterfly_3 (
        .in0_r(stage1_out2_r),
        .in0_i(stage1_out2_i),
        .in1_r(stage1_out3_r),
        .in1_i(stage1_out3_i),

        .twiddle_r(w2_real),   
        .twiddle_i(w2_imag),

        .f2out0_r(f4out1_r),
        .f2out0_i(f4out1_i),
        .f2out1_r(f4out3_r),
        .f2out1_i(f4out3_i)
    );
    
endmodule