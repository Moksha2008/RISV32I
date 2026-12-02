module riscv_top(
    input         clk,        // 100 MHz
    input         rst,        // reset (SW0): 1 = reset, 0 = run
    input  [7:0]  n,          // n  (SW1..SW8)
    output [15:0] led,        // sum in binary
    output [6:0]  seg,        // 7-segment: sum in decimal
    output [3:0]  an,
    output        dp
);
    // ---------- clock divider: 100 MHz / 4 = 25 MHz ----------
    wire clk_div, clk_cpu;
    clk_divider #(.DIV_BITS(2)) div_i (.clk_in(clk), .clk_out(clk_div));
    BUFG bufg_i (.I(clk_div), .O(clk_cpu));

    // ---------- synchronise switches (n and reset) to the CPU clock ----------
    reg [7:0] s1 = 8'd0, s2 = 8'd0;
    reg       r1 = 1'b1, r2 = 1'b1;
    always @(posedge clk_cpu) begin
        s1 <= n;    s2 <= s1;
        r1 <= rst;  r2 <= r1;
    end

    // ---------- processor ----------
    wire [31:0] pc, instr, mem_addr, mem_wdata, mem_rdata;
    wire        mem_we;

    instr_mem imem(.pc(pc), .instr(instr));

    riscv_core core(
        .clk(clk_cpu), .rst(r2),
        .pc(pc), .instr(instr),
        .mem_we(mem_we), .mem_addr(mem_addr),
        .mem_wdata(mem_wdata), .mem_rdata(mem_rdata)
    );

    data_mem dmem(
        .clk(clk_cpu), .we(mem_we),
        .addr(mem_addr), .wdata(mem_wdata), .rdata(mem_rdata),
        .sw(s2), .led(led)
    );

    // ---------- 7-segment display (shows the same value as the LEDs, in decimal) ----------
    seven_seg disp(.clk(clk_cpu), .value(led), .seg(seg), .an(an), .dp(dp));
endmodule
