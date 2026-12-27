module cv32e41p_top #(
    parameter int unsigned DataWidth = 64,
    parameter int unsigned MemDepth = 1024,
    parameter int unsigned AddrWidth = $clog2(MemDepth),
    // parameter InitFileData = "" // Default to empty (no load)
    parameter InitFileInstr = "" // Default to empty (no load)
    )(
        input logic clk_i,
        input logic rst_ni,
        // Interface of the CPU to the outside
        // OBI Interface for Data Memory (shared memory of the wrapper)
        output  logic data_req_o,
        input   logic data_gnt_i,
        input   logic data_rvalid_i,
        output  logic data_we_o,
        output  logic [3:0]  data_be_o,
        output  logic [AddrWidth-1:0] data_addr_o,
        output  logic [DataWidth-1:0] data_wdata_o,
        input   logic [DataWidth-1:0] data_rdata_i,
    );
    // Instantiate the CPU and SRAM nodes for Data and Instruction memory
    cv32e41p_core #(
        // Parameters
    ) core_i (
        .clk_i(clk_i),
        .rst_ni(rst_ni)
        // Instructions interface connections
        .instr_req_o(instr_req_o),
        .instr_gnt_i(instr_gnt_i),
        .instr_rvalid_i(instr_rvalid_i),
        .instr_addr_o(instr_addr_o),
        .instr_rdata_i(instr_rdata_i),
        // Data interface connections
        .data_req_o(data_req_o),
        .data_gnt_i(data_gnt_i),
        .data_rvalid_i(data_rvalid_i),
        .data_we_o(data_we_o),
        .data_be_o(data_be_o),
        .data_addr_o(data_addr_o),
        .data_wdata_o(data_wdata_o),
        .data_rdata_i(data_rdata_i)

    );

    //---------------------------
    // Internal Signals for OBI Interface
    //---------------------------
    logic instr_req_o;
    logic instr_gnt_i;
    logic instr_rvalid_i;
    logic [31:0] instr_addr_o;
    logic [31:0] instr_rdata_i;
    // Initialize signals to prevent X propagation at startup
    initial begin
        instr_req_o = 1'b0;
        instr_gnt_i = 1'b0;
        instr_rvalid_i = 1'b0;
        instr_addr_o = '0;
        instr_rdata_i = '0;
    end

    // SRAM for Data Memory (Shared Memory of Wrapper)
    

/*
    obi_ram_module #(
        .ObiCfg(obi_pkg::ObiDefaultConfig),
        .AddrWidth(AddrWidth),
        .DataWidth(DataWidth),
        .IdWidth(8),
        .MemDepth(MemDepth),
        .InitFile(InitFileData) // Pass the InitFile parameter
    ) data_mem_i (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        // Connect OBI interface signals here
    );
*/
    // SRAM for Instruction Memory
    obi_ram_module #(
        .ObiCfg(obi_conf_CT::ObiCustomConfig),
        .AddrWidth(AddrWidth),
        .DataWidth(DataWidth),
        .IdWidth(8),
        .MemDepth(MemDepth),
        .InitFile(InitFileInstr) // Pass the InitFile parameter
    ) instr_mem_i (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        // Connect OBI interface signals here
        .obi_req_i(instr_req_o),
        .gnt_o(instr_gnt_i),
        .rvalid_o(instr_rvalid_i),
        .we_i(1'b0), // Instruction memory is read-only
        .be_i(4'b1111), // Byte enable for full word
        .addr_i(instr_addr_o),
        .wdata_i(32'b0), // No write data for instruction memory
        .rdata_o(instr_rdata_i)
    );



endmodule
