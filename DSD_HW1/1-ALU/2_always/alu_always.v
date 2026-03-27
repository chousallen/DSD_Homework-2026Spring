`timescale 1ns/10ps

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
