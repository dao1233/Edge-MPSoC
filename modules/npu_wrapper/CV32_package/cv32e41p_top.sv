module cv32e41p_top #(
    parameter int unsigned DataWidth = 64,
    parameter int unsigned MemDepth = 1024,
    parameter int unsigned AddrWidth = $clog2(MemDepth),
    parameter InitFile = "" // Default to empty (no load)
    )(
        input logic clk_i,
        input logic rst_ni,
    );
    // Instantiate the CPU and SRAM nodes for Data and Instruction memory

endmodule
