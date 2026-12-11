module cv32e41p_top #(
    parameter int unsigned DataWidth = 64,
    parameter int unsigned MemDepth = 1024,
    parameter int unsigned AddrWidth = $clog2(MemDepth),
    parameter InitFileData = "" // Default to empty (no load)
    parameter InitFileInstr = "" // Default to empty (no load)
    )(
        input logic clk_i,
        input logic rst_ni,
        // Interface of the CPU to the outside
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


    // SRAM for Data Memory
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

    // SRAM for Instruction Memory
    obi_ram_module #(
        .ObiCfg(obi_pkg::ObiDefaultConfig),
        .AddrWidth(AddrWidth),
        .DataWidth(DataWidth),
        .IdWidth(8),
        .MemDepth(MemDepth),
        .InitFile(InitFileInstr) // Pass the InitFile parameter
    ) instr_mem_i (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        // Connect OBI interface signals here
    );



endmodule
