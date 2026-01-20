//module tb_butterfly;

//    localparam N = 32;

//    logic [N-1:0] in0_r, in0_i;
//    logic [N-1:0] in1_r, in1_i;
//    logic [N-1:0] tw_r, tw_i;

//    wire [N-1:0] out0_r, out0_i;
//    wire [N-1:0] out1_r, out1_i;

//    butterfly dut (
//        .in0_r(in0_r), .in0_i(in0_i),
//        .in1_r(in1_r), .in1_i(in1_i),
//        .twiddle_r(tw_r), .twiddle_i(tw_i),
//        .f2out0_r(out0_r), .f2out0_i(out0_i),
//        .f2out1_r(out1_r), .f2out1_i(out1_i)
//    );

//    function [31:0] f32(input real r);
//        f32 = $shortrealtobits(r);
//    endfunction

//    task show;
//        $display("OUT0 = %f + j%f",
//            $bitstoshortreal(out0_r),
//            $bitstoshortreal(out0_i)
//        );
//        $display("OUT1 = %f + j%f\n",
//            $bitstoshortreal(out1_r),
//            $bitstoshortreal(out1_i)
//        );
//    endtask

//    initial begin

//        // ------------------------------
//        // 1) All zeros
//        // ------------------------------
//        in0_r = f32(0); in0_i = f32(0);
//        in1_r = f32(0); in1_i = f32(0);
//        tw_r  = f32(1); tw_i  = f32(0);
//        #10; show();

//        // ------------------------------
//        // 2) Impulse
//        // ------------------------------
//        in0_r = f32(1); in0_i = f32(0);
//        in1_r = f32(0); in1_i = f32(0);
//        tw_r  = f32(1); tw_i  = f32(0);
//        #10; show();

//        // ------------------------------
//        // 3) Pure real inputs
//        // ------------------------------
//        in0_r = f32(2); in0_i = f32(0);
//        in1_r = f32(3); in1_i = f32(0);
//        tw_r  = f32(1); tw_i  = f32(0);
//        #10; show();

//        // ------------------------------
//        // 4) Pure imaginary
//        // ------------------------------
//        in0_r = f32(0); in0_i = f32(1);
//        in1_r = f32(0); in1_i = f32(2);
//        tw_r  = f32(1); tw_i  = f32(0);
//        #10; show();

//        // ------------------------------
//        // 5) Twiddle = -j
//        // ------------------------------
//        in0_r = f32(1); in0_i = f32(1);
//        in1_r = f32(1); in1_i = f32(1);
//        tw_r  = f32(1); tw_i  = f32(0); // W = -j
//        #10; show();

//        // ------------------------------
//        // 6) General complex case
//        // ------------------------------
//        in0_r = f32(1.5); in0_i = f32(-0.5);
//        in1_r = f32(-2.0); in1_i = f32(0.75);
//        tw_r  = f32(1);
//        tw_i  = f32(0);
//        #10; show();

//        $finish;
//    end

//endmodule



//`timescale 1ns / 1ps

//module fft4_tb;

//    // Parameters
//    parameter N = 32;

//    // Inputs
//    reg [N-1:0] in0_r, in0_i, in1_r, in1_i, in2_r, in2_i, in3_r, in3_i;

//    // Outputs
//    wire [N-1:0] f4out0_r, f4out0_i, f4out1_r, f4out1_i;
//    wire [N-1:0] f4out2_r, f4out2_i, f4out3_r, f4out3_i;

//    // Instantiate the Unit Under Test (UUT)
//    fft4 #(N) uut (
//        .in0_r(in0_r), .in0_i(in0_i),
//        .in1_r(in1_r), .in1_i(in1_i),
//        .in2_r(in2_r), .in2_i(in2_i),
//        .in3_r(in3_r), .in3_i(in3_i),
//        .f4out0_r(f4out0_r), .f4out0_i(f4out0_i),
//        .f4out1_r(f4out1_r), .f4out1_i(f4out1_i),
//        .f4out2_r(f4out2_r), .f4out2_i(f4out2_i),
//        .f4out3_r(f4out3_r), .f4out3_i(f4out3_i)
//    );

//    // Task to apply stimulus and display results
//    task drive_test(
//        input shortreal r0, input shortreal i0,
//        input shortreal r1, input shortreal i1,
//        input shortreal r2, input shortreal i2,
//        input shortreal r3, input shortreal i3
//    );
//        begin
//            // Convert shortreal (FP32) to 32-bit bits
//            in0_r = $shortrealtobits(r0); in0_i = $shortrealtobits(i0);
//            in1_r = $shortrealtobits(r1); in1_i = $shortrealtobits(i1);
//            in2_r = $shortrealtobits(r2); in2_i = $shortrealtobits(i2);
//            in3_r = $shortrealtobits(r3); in3_i = $shortrealtobits(i3);

//            #10; // Wait for combinational logic to settle

//            $display("--- Test Case ---");
//            $display("Input:  (%f + j%f), (%f + j%f), (%f + j%f), (%f + j%f)", r0, i0, r1, i1, r2, i2, r3, i3);
//            $display("Output: (%f + j%f), (%f + j%f), (%f + j%f), (%f + j%f)", 
//                $bitstoshortreal(f4out0_r), $bitstoshortreal(f4out0_i),
//                $bitstoshortreal(f4out1_r), $bitstoshortreal(f4out1_i),
//                $bitstoshortreal(f4out2_r), $bitstoshortreal(f4out2_i),
//                $bitstoshortreal(f4out3_r), $bitstoshortreal(f4out3_i));
//            $display("");
//        end
//    endtask

//    initial begin
//        $display("Starting FFT4 FP32 Testbench...\n");

//        // Case 1: DC Signal (All real 1.0)
//        // Expected: [4, 0, 0, 0]
//        drive_test(1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0);
//        #20;
//        // Case 2: Unit Impulse
//        // Expected: [1, 1, 1, 1]
//        drive_test(1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
//        #20;
//        // Case 3: Complex Sine Wave (e^j*2*pi*k*n/N)
//        // Expected: Peak at bin 1
//        drive_test(1.0, 0.0, 0.0, 1.0, -1.0, 0.0, 0.0, -1.0);
//        #20;
//        $finish;
//    end

//endmodule

`timescale 1ns / 1ps

module fft8_tb;

    // Parameters
    parameter N = 32;

    // Inputs (8 complex pairs)
    reg [N-1:0] in0_r, in0_i, in1_r, in1_i, in2_r, in2_i, in3_r, in3_i;
    reg [N-1:0] in4_r, in4_i, in5_r, in5_i, in6_r, in6_i, in7_r, in7_i;

    // Outputs (8 complex pairs)
    wire [N-1:0] out0_r, out0_i, out1_r, out1_i, out2_r, out2_i, out3_r, out3_i;
    wire [N-1:0] out4_r, out4_i, out5_r, out5_i, out6_r, out6_i, out7_r, out7_i;

    // Instantiate the 8-point FFT Module
    ifft8_using_4point #(N) uut (
        .in0_r(in0_r), .in0_i(in0_i), .in1_r(in1_r), .in1_i(in1_i),
        .in2_r(in2_r), .in2_i(in2_i), .in3_r(in3_r), .in3_i(in3_i),
        .in4_r(in4_r), .in4_i(in4_i), .in5_r(in5_r), .in5_i(in5_i),
        .in6_r(in6_r), .in6_i(in6_i), .in7_r(in7_r), .in7_i(in7_i),

        .out0_r(out0_r), .out0_i(out0_i), .out1_r(out1_r), .out1_i(out1_i),
        .out2_r(out2_r), .out2_i(out2_i), .out3_r(out3_r), .out3_i(out3_i),
        .out4_r(out4_r), .out4_i(out4_i), .out5_r(out5_r), .out5_i(out5_i),
        .out6_r(out6_r), .out6_i(out6_i), .out7_r(out7_r), .out7_i(out7_i)
    );

    // Task to apply stimulus for 8 points
    task drive_test8(
        input shortreal r0, input shortreal i0,
        input shortreal r1, input shortreal i1,
        input shortreal r2, input shortreal i2,
        input shortreal r3, input shortreal i3,
        input shortreal r4, input shortreal i4,
        input shortreal r5, input shortreal i5,
        input shortreal r6, input shortreal i6,
        input shortreal r7, input shortreal i7
    );
        begin
            in0_r = $shortrealtobits(r0); in0_i = $shortrealtobits(i0);
            in1_r = $shortrealtobits(r1); in1_i = $shortrealtobits(i1);
            in2_r = $shortrealtobits(r2); in2_i = $shortrealtobits(i2);
            in3_r = $shortrealtobits(r3); in3_i = $shortrealtobits(i3);
            in4_r = $shortrealtobits(r4); in4_i = $shortrealtobits(i4);
            in5_r = $shortrealtobits(r5); in5_i = $shortrealtobits(i5);
            in6_r = $shortrealtobits(r6); in6_i = $shortrealtobits(i6);
            in7_r = $shortrealtobits(r7); in7_i = $shortrealtobits(i7);

            #10; // Settling time

            $display("--- 8-Point IFFT Test Case ---");
            $display("In:  0:(%f, %f) 1:(%f, %f) 2:(%f, %f) 3:(%f, %f)", r0, i0, r1, i1, r2, i2, r3, i3);
            $display("     4:(%f, %f) 5:(%f, %f) 6:(%f, %f) 7:(%f, %f)", r4, i4, r5, i5, r6, i6, r7, i7);
            
            $display("Out: 0:(%f, %f) 1:(%f, %f) 2:(%f, %f) 3:(%f, %f)", 
                $bitstoshortreal(out0_r), $bitstoshortreal(out0_i), $bitstoshortreal(out1_r), $bitstoshortreal(out1_i),
                $bitstoshortreal(out2_r), $bitstoshortreal(out2_i), $bitstoshortreal(out3_r), $bitstoshortreal(out3_i));
            $display("     4:(%f, %f) 5:(%f, %f) 6:(%f, %f) 7:(%f, %f)", 
                $bitstoshortreal(out4_r), $bitstoshortreal(out4_i), $bitstoshortreal(out5_r), $bitstoshortreal(out5_i),
                $bitstoshortreal(out6_r), $bitstoshortreal(out6_i), $bitstoshortreal(out7_r), $bitstoshortreal(out7_i));
            $display("------------------------------\n");
        end
    endtask

    initial begin
        $display("Starting FFT8 FP32 Testbench...\n");

        // Case 1: DC Signal (Constant 1.0)
        // Expected: Bin 0 should be 8.0 (sum of all inputs), others 0.0
        drive_test8(1.0,0.0, 1.0,0.0, 1.0,0.0, 1.0,0.0, 1.0,0.0, 1.0,0.0, 1.0,0.0, 1.0,0.0);

        // Case 2: Unit Impulse at x[0]
        // Expected: All bins should be (1.0, 0.0)
        drive_test8(1.0,0.0, 0.0,0.0, 0.0,0.0, 0.0,0.0, 0.0,0.0, 0.0,0.0, 0.0,0.0, 0.0,0.0);

        // Case 3: Complex Exponential (Full Cycle)
        // Expected: Magnitude spike at Bin 1
        // (Values calculated for e^(j*2*pi*n/8))
        drive_test8(1.0, 0.0,       // n=0
                    0.707, 0.707,   // n=1
                    0.0, 1.0,       // n=2
                   -0.707, 0.707,   // n=3
                   -1.0, 0.0,       // n=4
                   -0.707, -0.707,  // n=5
                    0.0, -1.0,      // n=6
                    0.707, -0.707); // n=7

        #20;
        $finish;
    end

endmodule