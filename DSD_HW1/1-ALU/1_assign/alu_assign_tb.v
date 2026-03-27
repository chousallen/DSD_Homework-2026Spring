//continuous assignment tb
`timescale 1ns/10ps
`define CYCLE   10
`define HCYCLE  5

module alu_assign_tb;
    reg  [3:0] ctrl;
    reg  [7:0] x;
    reg  [7:0] y;
    wire       carry;
    wire [7:0] out;
    reg  [8:0] expect;
    integer    pass_cnt;
    integer    fail_cnt;
    integer    fail_print_cnt;
    integer    ctrl_i;
    integer    x_i;
    integer    y_i;

    alu_assign alu_assign(
        .ctrl(ctrl),
        .x(x),
        .y(y),
        .carry(carry),
        .out(out)
    );

   initial begin
        $dumpfile("alu_assign.vcd");
        $dumpvars;
    //    $fsdbDumpfile("alu_assign.fsdb");
    //    $fsdbDumpvars;
   end

    task run_case;
        input [3:0] t_ctrl;
        input [7:0] t_x;
        input [7:0] t_y;
        begin
            case (t_ctrl)
                4'b0000: expect = {{1{t_x[7]}}, t_x} + {{1{t_y[7]}}, t_y};
                4'b0001: expect = {{1{t_x[7]}}, t_x} - {{1{t_y[7]}}, t_y};
                4'b0010: expect = {1'b0, (t_x & t_y)};
                4'b0011: expect = {1'b0, (t_x | t_y)};
                4'b0100: expect = {1'b0, (~t_x)};
                4'b0101: expect = {1'b0, (t_x ^ t_y)};
                4'b0110: expect = {1'b0, ~(t_x | t_y)};
                4'b0111: expect = {1'b0, (t_y << t_x[2:0])};
                4'b1000: expect = {1'b0, (t_y >> t_x[2:0])};
                4'b1001: expect = {1'b0, t_x[7], t_x[7:1]};
                4'b1010: expect = {1'b0, t_x[6:0], t_x[7]};
                4'b1011: expect = {1'b0, t_x[0], t_x[7:1]};
                4'b1100: expect = (t_x == t_y) ? 9'h001 : 9'h000;
                default: expect = 9'h000;
            endcase

            ctrl = t_ctrl;
            x    = t_x;
            y    = t_y;

            #1;
            if ({carry, out} === expect) begin
                pass_cnt = pass_cnt + 1;
            end else begin
                fail_cnt = fail_cnt + 1;
                if (fail_print_cnt < 20) begin
                    fail_print_cnt = fail_print_cnt + 1;
                    $display("FAIL ctrl=%b x=%h y=%h expect={%b,%h} got={%b,%h}",
                             t_ctrl, t_x, t_y, expect[8], expect[7:0], carry, out);
                end
            end
        end
    endtask

    initial begin
        pass_cnt = 0;
        fail_cnt = 0;
        fail_print_cnt = 0;

        ctrl = 4'b1101;
        x    = 8'd0;
        y    = 8'd0;

        #1;

        for (ctrl_i = 0; ctrl_i < 16; ctrl_i = ctrl_i + 1) begin
            for (x_i = 0; x_i < 256; x_i = x_i + 1) begin
                for (y_i = 0; y_i < 256; y_i = y_i + 1) begin
                    run_case(ctrl_i[3:0], x_i[7:0], y_i[7:0]);
                end
            end
        end

        $display("====================================================");
        $display("alu_assign TB summary: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $display("====================================================");

        #(`CYCLE);
        if (fail_cnt == 0) $finish;
        else $stop;
    end

endmodule
