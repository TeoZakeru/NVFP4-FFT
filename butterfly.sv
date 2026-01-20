module butterfly2#(
    parameter N = 32
)(
    input  [N-1:0] in0_r,
    input  [N-1:0] in0_i,
    input  [N-1:0] in1_r,
    input  [N-1:0] in1_i,
    
    input  [N-1:0] twiddle_r,
    input  [N-1:0] twiddle_i,
    
    output [N-1:0] f2out0_r,
    output [N-1:0] f2out0_i,
    output [N-1:0] f2out1_r,
    output [N-1:0] f2out1_i
    );
    
    wire [N-1:0] p0, p1, p2, p3;
    wire [N-1:0] t0, t1;
    
    
    fp32_multiplier mul0(.a(in1_r), .b(twiddle_r), .y(p0));
    fp32_multiplier mul1(.a(in1_i), .b(twiddle_i), .y(p1));
    fp32_multiplier mul2(.a(in1_r), .b(twiddle_i), .y(p2));
    fp32_multiplier mul3(.a(in1_i), .b(twiddle_r), .y(p3));
    
    fp32_adder temp0(.a(p0), .b({~p1[N-1], p1[N-2:0]}), .result(t0));
    fp32_adder temp1(.a(p2), .b(p3), .result(t1));
    
    fp32_adder a0(.a(in0_r), .b(t0), .result(f2out0_r));
    fp32_adder a1(.a(in0_i), .b(t1), .result(f2out0_i));
    fp32_adder a2(.a(in0_r), .b({~t0[N-1], t0[N-2:0]}), .result(f2out1_r));
    fp32_adder a3(.a(in0_i), .b({~t1[N-1], t1[N-2:0]}), .result(f2out1_i));    
    
    
endmodule
