// Your single-cycle RISC-V code

module core (
    input clk,
    input rst_n,

    // for mem_D
    output mem_wen_D,          // high: writes data to D-mem, low: reads data from D-mem
    output [31:0] mem_addr_D,  // the specific address to fetch/store data
    output [31:0] mem_wdata_D, // data writing to D-mem
    input  [31:0] mem_rdata_D, // data reading from D-mem

    // for mem_I
    output [31:0] mem_addr_I,  // the fetching address of next instruction
    input  [31:0] mem_rdata_I  // instruction reading from I-mem
);



endmodule