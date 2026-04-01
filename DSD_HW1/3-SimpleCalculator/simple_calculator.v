module register_file(
    Clk  ,
    WEN  ,
    RW   ,
    busW ,
    RX   ,
    RY   ,
    busX ,
    busY
);
input        Clk, WEN;
input  [2:0] RW, RX, RY;
input  [7:0] busW;
output [7:0] busX, busY;

// write your design here, you can delcare your own wires and regs. 
// The code below is just an eaxmple template
reg [7:0] r0_w, r1_w, r2_w, r3_w, r4_w, r5_w, r6_w, r7_w;
reg [7:0] r0_r, r1_r, r2_r, r3_r, r4_r, r5_r, r6_r, r7_r;

assign busX =   (RX == 3'h0) ? r0_r:
                (RX == 3'h1) ? r1_r:
                (RX == 3'h2) ? r2_r:
                (RX == 3'h3) ? r3_r:
                (RX == 3'h4) ? r4_r:
                (RX == 3'h5) ? r5_r:
                (RX == 3'h6) ? r6_r:
                r7_r;

assign busY =   (RY == 3'h0) ? r0_r:
                (RY == 3'h1) ? r1_r:
                (RY == 3'h2) ? r2_r:
                (RY == 3'h3) ? r3_r:
                (RY == 3'h4) ? r4_r:
                (RY == 3'h5) ? r5_r:
                (RY == 3'h6) ? r6_r:
                r7_r;

always @(*) begin
    r0_w = 8'h00;  // r0 is always zero (read-only)
    r1_w = r1_r;
    r2_w = r2_r;
    r3_w = r3_r;
    r4_w = r4_r;
    r5_w = r5_r;
    r6_w = r6_r;
    r7_w = r7_r;

    if (WEN) begin // if write
        case (RW)
            3'h1: r1_w = busW;
            3'h2: r2_w = busW;
            3'h3: r3_w = busW;
            3'h4: r4_w = busW;
            3'h5: r5_w = busW;
            3'h6: r6_w = busW;
            3'h7: r7_w = busW;
        endcase
    end
end

always@(posedge Clk) begin
    r0_r <= 8'h00;  // r0 is always 0, cannot be written
    r1_r <= r1_w;
    r2_r <= r2_w;
    r3_r <= r3_w;
    r4_r <= r4_w;
    r5_r <= r5_w;
    r6_r <= r6_w;
    r7_r <= r7_w;
end

endmodule

//RT level (event-driven)
module alu_always(
    ctrl,
    x,
    y,
    carry,
    out
);

    input  [3:0] ctrl;
    input signed [7:0] x;
    input signed [7:0] y;
    output reg      carry;
    output reg [7:0] out;

    always @(*) begin
        case (ctrl)
            4'b0000: {carry, out} = x+y;
            4'b0001: {carry, out} = x-y;
            4'b0010: {carry, out} = {1'b0, x&y};
            4'b0011: {carry, out} = {1'b0, x|y};
            4'b0100: {carry, out} = {1'b0, ~x};
            4'b0101: {carry, out} = {1'b0, x^y};
            4'b0110: {carry, out} = {1'b0, ~(x|y)};
            4'b0111: {carry, out} = {1'b0, y<<x[2:0]};
            4'b1000: {carry, out} = {1'b0, y>>x[2:0]};
            4'b1001: {carry, out} = {1'b0, x[7], x[7:1]};
            4'b1001: {carry, out} = {1'b0, x[6:0], x[7]};
            4'b1010: {carry, out} = {1'b0, x[6:0], x[7]};
            4'b1011: {carry, out} = {1'b0, x[0], x[7:1]};
            4'b1100: {carry, out} = {1'b0, (x==y)?8'd1:8'd0};
            default: {carry, out} = 0;
        endcase
    end

endmodule

module simple_calculator(
    Clk,
    WEN,
    RW,
    RX,
    RY,
    DataIn,
    Sel,
    Ctrl,
    busY,
    Carry
);

    input        Clk;
    input        WEN;
    input  [2:0] RW, RX, RY;
    input  [7:0] DataIn;
    input        Sel;
    input  [3:0] Ctrl;
    output [7:0] busY;
    output       Carry;

// declaration of wire/reg
wire [7:0] rf_x_w, rf_y_w, alu_o_w;
reg [7:0] alu_x_r;
// submodule instantiation

register_file rf(.Clk(Clk), .WEN(WEN), .RW(RW), .busW(alu_o_w),
                 .RX(RX), .RY(RY), .busX(rf_x_w), .busY(rf_y_w));

always @(*) begin
    if (Sel) begin
        alu_x_r = rf_x_w;
    end else begin
        alu_x_r = DataIn;
    end
end

alu_always alu(.ctrl(Ctrl), .x(alu_x_r), .y(rf_y_w), .carry(Carry), .out(alu_o_w));

assign busY = alu_o_w;

endmodule
