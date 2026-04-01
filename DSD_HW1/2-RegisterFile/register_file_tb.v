`timescale 1ns/10ps
`define CYCLE  10
`define HCYCLE  5

module register_file_tb;
    // port declaration for design-under-test
    reg Clk, WEN;
    reg  [2:0] RW, RX, RY;
    reg  [7:0] busW;
    wire [7:0] busX, busY;

    // instantiate the design-under-test
    register_file rf(
        Clk  ,
        WEN  ,
        RW   ,
        busW ,
        RX   ,
        RY   ,
        busX ,
        busY
    );

    // write your test pattern here

    // Clock generation
    always #`HCYCLE Clk = ~Clk;
    
    integer i;  // Loop counter
    reg [7:0] expected_value;
    reg [7:0] written_data [0:7];  // Store written values for comparison
    reg [2:0] read_index;  // Temporary variable for reading

    initial begin
        // Initialize signals
        Clk = 1'b1;
        WEN = 1'b0;
        RW  = 3'b0;
        RX  = 3'b0;
        RY  = 3'b0;
        busW = 8'b0;
        
        // VCD dump setup
        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);
        
        // Wait for initial setup
        #(`CYCLE * 1);
        
        //========================================
        // PERIOD 1: Write to all registers
        //========================================
        $display("\n========== PERIOD 1: Write to all registers ==========\n");
        $display("--- Writing pattern to r0-r7: 0x00, 0x11, 0x22, ..., 0x77 ---");
        
        for (i = 0; i <= 7; i = i + 1) begin
            WEN = 1'b1;
            RW = i[2:0];
            if (i == 0)
                busW = 8'h00;  // r0 always 0
            else
                busW = {i[3:0], i[3:0]};  // Pattern: 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77
            written_data[i] = busW;
            #`CYCLE;
            $display("  Write r%d <- 0x%02h", i, busW);
        end
        
        WEN = 1'b0;
        #`CYCLE;
        
        //========================================
        // PERIOD 2: Dual port reads (X: r0-r7, Y: r7-r0)
        //========================================
        $display("\n========== PERIOD 2: Dual port reads ==========\n");
        $display("--- X reads r0-r7, Y reads r7-r0 simultaneously ---\n");
        
        for (i = 0; i <= 7; i = i + 1) begin
            // RX reads from r0 to r7 (0, 1, 2, 3, 4, 5, 6, 7)
            RX = i[2:0];
            
            // RY reads from r7 to r0 (7, 6, 5, 4, 3, 2, 1, 0)
            read_index = 7 - i;
            RY = read_index[2:0];
            
            #`CYCLE;
            
            $display("  Cycle %d: busX (r%d) = 0x%02h | busY (r%d) = 0x%02h", 
                     i, i, busX, (7-i), busY);
        end
        #`CYCLE;
        
        //========================================
        // PERIOD 3: Read while writing
        //========================================
        $display("\n========== PERIOD 3: Read while writing ==========\n");
        $display("--- Write r0-r7 <- 0xF0, 0xF1, ..., 0xF7 ---");
        $display("--- X reads r7, r0-r6 (shifted) [OLD data before write] ---");
        $display("--- Y reads r0-r7 (sequential) [OLD data before write] ---\n");
        
        // Cycle 0-7: Set up write and read signals, but DISPLAY before clock edge
        for (i = 0; i <= 7; i = i + 1) begin
            WEN = 1'b1;
            RW = i[2:0];
            busW = {4'hF, i[3:0]};  // Pattern: 0xF0, 0xF1, 0xF2, ..., 0xF7
            written_data[i] = busW;
            
            // RX reads: r7, r0, r1, r2, r3, r4, r5, r6 (shifted pattern)
            if (i == 0)
                RX = 3'h7;  // First cycle: read r7
            else begin
                read_index = i - 1;
                RX = read_index[2:0];  // Then read r0-r6 sequentially
            end
            
            // RY reads: r0, r1, r2, r3, r4, r5, r6, r7 (sequential)
            RY = i[2:0];
            
            // Display what will be read (current register state BEFORE write)
            $display("  Cycle %d (BEFORE write): busX (r%d) = 0x%02h | busY (r%d) = 0x%02h | Will write r%d <- 0x%02h",
                     i, (i==0 ? 7 : i-1), busX, i, busY, i, busW);
            
            #`CYCLE;
            
            // Display what is read AFTER write (should be new values written now)
            $display("           (AFTER write):  busX (r%d) = 0x%02h | busY (r%d) = 0x%02h",
                     i, busX, i, busY);
        end
        
        WEN = 1'b0;
        #`CYCLE;
        
        //========================================
        // Verification: Check all values were written
        //========================================
        $display("\n========== Final Verification ==========\n");
        $display("--- Verifying values written in PERIOD 3 ---\n");
        
        for (i = 0; i <= 7; i = i + 1) begin
            RX = i[2:0];
            RY = 3'b0;
            #`CYCLE;
            expected_value = {4'hF, i[3:0]};
            if (i == 0) expected_value = 8'h00;  // r0 always 0
            
            if (busX === expected_value)
                $display("  r%d = 0x%02h ✓ PASS", i, busX);
            else
                $display("  r%d = 0x%02h ✗ FAIL (expected 0x%02h)", i, busX, expected_value);
        end
        #`CYCLE;
        
        $display("\n========== All tests completed! ==========\n");
        $finish;
    end


endmodule
