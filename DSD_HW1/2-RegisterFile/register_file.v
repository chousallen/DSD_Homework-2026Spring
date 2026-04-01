`timescale 1ns/10ps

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
