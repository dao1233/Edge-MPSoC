module cpu_bfm_cv32(
    input logic clk_i,
    input logic rst_ni,

    // Data memory interface
    output logic        data_req_o,
    input  logic        data_gnt_i,
    input  logic        data_rvalid_i,
    output logic        data_we_o,
    output logic [ 3:0] data_be_o,
    output logic [31:0] data_addr_o,
    output logic [31:0] data_wdata_o,
    input  logic [31:0] data_rdata_i,
    )

    logic req;
    
    always_comb begin
        if (!rst_ni)
            data_req_o = 1'b0;
            data_we_o = 1'b0;
            data_be_o = 4'b0000;
            data_addr_o = 32'h00000000;
            data_wdata_o = 32'h00000000;
        else
            data_req_o = req;
            data_we_o = req; // Assuming write enable is tied to request for simplicity
            data_be_o = 4'b1111; // Assuming all bytes are enabled for simplicity
            data_addr_o = 32'h00000000; // Placeholder address
            data_wdata_o = 32'h00000000; // Placeholder data

    end

    // =========================================================================
    // INITIALIZATION
    // =========================================================================
    initial begin
        req = 1'b0;
    end


endmodule