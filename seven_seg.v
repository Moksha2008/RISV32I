// Shows a 16-bit value in DECIMAL on the 4-digit 7-segment display of the Basys3.
// Value 0..9999 is shown with leading zeros blanked.
// Value above 9999 does not fit in 4 digits, so "----" is shown
// (the LEDs still show the exact binary value).
module seven_seg(
    input        clk,          // fast enough for scanning (25 MHz is fine)
    input  [15:0] value,
    output reg [6:0] seg,      // {g,f,e,d,c,b,a}, active low
    output reg [3:0] an,       // digit select, active low
    output       dp            // decimal point, active low (kept off)
);
    assign dp = 1'b1;

    // scan counter: top 2 bits pick the digit (about 760 Hz full refresh at 25 MHz)
    reg [14:0] cnt = 15'd0;
    always @(posedge clk) cnt <= cnt + 1'b1;
    wire [1:0] sel = cnt[14:13];

    // split the value into decimal digits
    wire [15:0] ones_w  =  value         % 16'd10;
    wire [15:0] tens_w  = (value / 10)   % 16'd10;
    wire [15:0] hund_w  = (value / 100)  % 16'd10;
    wire [15:0] thou_w  = (value / 1000) % 16'd10;
    wire        over    = (value > 16'd9999);

    // digit codes: 0-9 = number, 10 = blank, 11 = dash
    reg [3:0] digit;
    always @(*) begin
        case (sel)
            2'd0:    digit = over ? 4'd11 : ones_w[3:0];
            2'd1:    digit = over ? 4'd11 : (value < 10   ? 4'd10 : tens_w[3:0]);
            2'd2:    digit = over ? 4'd11 : (value < 100  ? 4'd10 : hund_w[3:0]);
            default: digit = over ? 4'd11 : (value < 1000 ? 4'd10 : thou_w[3:0]);
        endcase

        an = ~(4'b0001 << sel);          // enable one digit at a time
    end

    // segment decoder (0 = segment ON)
    always @(*) begin
        case (digit)
            4'd0:    seg = 7'b1000000;
            4'd1:    seg = 7'b1111001;
            4'd2:    seg = 7'b0100100;
            4'd3:    seg = 7'b0110000;
            4'd4:    seg = 7'b0011001;
            4'd5:    seg = 7'b0010010;
            4'd6:    seg = 7'b0000010;
            4'd7:    seg = 7'b1111000;
            4'd8:    seg = 7'b0000000;
            4'd9:    seg = 7'b0010000;
            4'd11:   seg = 7'b0111111;   // dash
            default: seg = 7'b1111111;   // blank
        endcase
    end
endmodule
