module stream_controller #(
    //parameters
    // Memory configuration parameters
    parameter int unsigned	AddrWidth = 32,
    parameter int unsigned	DataWidth = 64,
    parameter int unsigned	IdWidth = 8,
    parameter int unsigned	MemDepth = 1024,
    parameter int unsigned	NumBanks = 1,
    // Width of AXI data bus in bits
    parameter AXI_DATA_WIDTH = 32,
    // Width of AXI stream interfaces in bits
    parameter AXIS_DATA_WIDTH = AXI_DATA_WIDTH,
    /// Dependent parameter, do not override. Memory data type.
    localparam type mem_data_t = logic [DataWidth/NumBanks-1:0],
    
) (
    input logic clk_i,
    input logic rst_ni,
    input wire [AXI_DATA_WIDTH-1:0] data_stream_i,

    /// Memory stream master, write data for this bank. Valid when `mem_req_o`.
    output mem_data_t      [NumBanks-1:0]  mem_wdata_o,
);
    
endmodule