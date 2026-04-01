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
        
        // Wait for initial setup
        #(`CYCLE * 1);
        
        //========================================
        // CYCLE 1: First complete write/read cycle
        //========================================
        $display("\n========== CYCLE 1: First Write/Read Cycle ==========\n");
        
        // Write pattern 1: r0-r7 with values 0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77
        $display("--- Writing first pattern to all registers ---");
        for (i = 0; i <= 7; i = i + 1) begin
            WEN = 1'b1;
            RW = i[2:0];
            if (i == 0) 
                busW = 8'hFF;  // Try to write 0xFF to r0 (should remain 0)
            else
                busW = {i[3:0], i[3:0]};  // Pattern: 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77
            written_data[i] = busW;
            #`CYCLE;
        end
        WEN = 1'b0;
        #`CYCLE;
        
        // Read back and verify pattern 1
        $display("\n--- Reading and verifying first pattern ---");
        for (i = 0; i <= 7; i = i + 1) begin
            RX = i[2:0];
            RY = 3'b0;  // Always read r0 from busY for verification
            #`CYCLE;
            expected_value = written_data[i];
            if (i == 0) expected_value = 8'h00;  // r0 must stay 0 despite write attempt
            
            if (busX === expected_value)
                $display("  r%d = 0x%02h ✓ PASS", i, busX);
            else
                $display("  r%d = 0x%02h ✗ FAIL (expected 0x%02h)", i, busX, expected_value);
        end
        #`CYCLE;
        
        //========================================
        // CYCLE 2: Second complete write/read cycle with different pattern
        //========================================
        $display("\n========== CYCLE 2: Second Write/Read Cycle ==========\n");
        
        // Write pattern 2: r0-r7 with values 0x00, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF, 0x12
        $display("--- Writing second pattern to all registers ---");
        for (i = 0; i <= 7; i = i + 1) begin
            WEN = 1'b1;
            RW = i[2:0];
            case (i)
                0: busW = 8'hAA;  // Try to write 0xAA to r0 (should remain 0)
                1: busW = 8'hAA;
                2: busW = 8'hBB;
                3: busW = 8'hCC;
                4: busW = 8'hDD;
                5: busW = 8'hEE;
                6: busW = 8'hFF;
                7: busW = 8'h12;
            endcase
            written_data[i] = busW;
            #`CYCLE;
        end
        WEN = 1'b0;
        #`CYCLE;
        
        // Read back and verify pattern 2
        $display("\n--- Reading and verifying second pattern ---");
        for (i = 0; i <= 7; i = i + 1) begin
            RX = i[2:0];
            RY = 3'b0;
            #`CYCLE;
            expected_value = written_data[i];
            if (i == 0) expected_value = 8'h00;  // r0 must stay 0 despite write attempt
            
            if (busX === expected_value)
                $display("  r%d = 0x%02h ✓ PASS", i, busX);
            else
                $display("  r%d = 0x%02h ✗ FAIL (expected 0x%02h)", i, busX, expected_value);
        end
        #`CYCLE;
        
        //========================================
        // Additional cross-check test
        //========================================
        $display("\n========== Cross-Check: Dual Port Reads ==========\n");
        $display("--- Reading pairs of registers simultaneously ---");
        for (i = 0; i <= 3; i = i + 1) begin
            RX = i[2:0];
            read_index = i + 4;
            RY = read_index[2:0];
            #`CYCLE;
            $display("  busX (r%d) = 0x%02h | busY (r%d) = 0x%02h", i, busX, (i+4), busY);
        end
        #`CYCLE;
        
        //========================================
        // Verify r0 write protection
        //========================================
        $display("\n========== Write Protection Test ==========\n");
        $display("--- Attempting to write various nonzero values to r0 ---");
        for (i = 0; i < 3; i = i + 1) begin
            case (i)
                0: busW = 8'h55;
                1: busW = 8'hCC;
                2: busW = 8'h7F;
            endcase
            $display("  Attempting write of 0x%02h to r0...", busW);
            WEN = 1'b1;
            RW = 3'h0;
            #`CYCLE;
            WEN = 1'b0;
            #`CYCLE;
            RX = 3'h0;
            #`CYCLE;
            if (busX === 8'h00)
                $display("    r0 = 0x%02h ✓ PASS - r0 unchanged", busX);
            else
                $display("    r0 = 0x%02h ✗ FAIL - r0 was modified!", busX);
            #`CYCLE;
        end
        
        $display("\n========== All tests completed! ==========\n");
        $finish;
    end


endmodule
