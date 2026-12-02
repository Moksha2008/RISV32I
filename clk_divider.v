// Clock divider: clk_out = clk_in / (2 ** DIV_BITS)
// DIV_BITS = 2  ->  100 MHz / 4 = 25 MHz  (used for the CPU)
module clk_divider #(
    parameter DIV_BITS = 2
)(
    input  clk_in,
    output clk_out
);
    reg [DIV_BITS-1:0] cnt = 0;

    always @(posedge clk_in)
        cnt <= cnt + 1'b1;

    assign clk_out = cnt[DIV_BITS-1];
endmodule
