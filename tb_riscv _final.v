`timescale 1ns / 1ps
module tb_riscv;
    reg         clk = 0;
    reg         rst = 1;
    reg  [7:0]  n   = 8'd0;
    wire [15:0] led;
    wire [6:0]  seg;
    wire [3:0]  an;
    wire        dp;

    riscv_top dut(.clk(clk), .rst(rst), .n(n), .led(led), .seg(seg), .an(an), .dp(dp));

    always #5 clk = ~clk;   // 100 MHz

    initial begin
        #100 rst = 0;

        n = 8'd10;   #50000;
        $display("n=%0d  sum=%0d (expected 55)",   n, led);

        n = 8'd100;  #100000;
        $display("n=%0d  sum=%0d (expected 5050)", n, led);

        n = 8'd0;    #50000;
        $display("n=%0d  sum=%0d (expected 0)",    n, led);

        n = 8'd255;  #200000;
        $display("n=%0d  sum=%0d (expected 32640, display shows ----)", n, led);

        $finish;
    end
endmodule
