`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/19/2026 05:54:52 PM
// Design Name: 
// Module Name: fp4_multiplier_tb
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

module fp4_multiplier_tb;

    reg  [3:0] a;
    reg  [3:0] b;
    wire [3:0] y;
    wire flag_inf, flag_nan, flag_zero, flag_overflow, flag_underflow;

    // Instantiate DUT
    fp4_multiplier dut(
        .a(a),
        .b(b),
        .y(y),
        .flag_inf(flag_inf),
        .flag_nan(flag_nan),
        .flag_zero(flag_zero),
        .flag_overflow(flag_overflow),
        .flag_underflow(flag_underflow)
    );

    // Task to display results nicely
    task show;
        begin
            $display("a=%b  b=%b  -> y=%b | INF=%b NAN=%b ZERO=%b OVF=%b UNF=%b",
                      a, b, y, flag_inf, flag_nan, flag_zero, flag_overflow, flag_underflow);
        end
    endtask

    initial begin
        $display("----- FP4 MULTIPLIER TEST -----");

        // ---- Basic normal numbers ----
        a = 4'b0101; // +3
        b = 4'b0101; // +3
        #10; show();

        a = 4'b0010; // +1.0
        b = 4'b0010; // +1.0
        #10; show();

        a = 4'b0100; // +2.0
        b = 4'b0010; // +1.0
        #10; show();

        a = 4'b0000; // +0
        b = 4'b0101; // +1.5
        #10; show();

        a = 4'b0110; // +inf
        b = 4'b0010; // +1.0
        #10; show();

        a = 4'b0111; // NaN
        b = 4'b0010; 
        #10; show();

        a = 4'b0110; // +inf
        b = 4'b0000; // 0
        #10; show();
        
        a = 4'b0101; // +3
        b = 4'b0001; // +0.75
        #10; show();

        // ---- Negative test ----
        a = 4'b1101; // -3
        b = 4'b0010; // +1.0
        #10; show();
        
        a = 4'b1011; // -1.5
        b = 4'b0011; // +1.5
        #10; show();
        
        a = 4'b1011; // -1.5
        b = 4'b0001; // +0.75
        #10; show();

        $display("----- TEST DONE -----");
        $finish;
    end

endmodule