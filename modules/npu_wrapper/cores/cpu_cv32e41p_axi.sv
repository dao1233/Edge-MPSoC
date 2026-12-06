module cpu_cv32e41p_axi #(
        parameter		 type axi_req_t = logic, 
        parameter		 type axi_resp_t = logic, 
        parameter		 type obi_req_t = logic, 
        parameter		 type obi_resp_t = logic, 
        parameter int unsigned AxiDataWidth = 32
        ) (
            input logic  clk,
            input logic  resetn, 
            output logic cpu_trap,

            // OBI interface for instructions
            output axi_req_t axi_req_instr_o,
            input axi_resp_t axi_resp_instr_i,

            // OBI interface for data
            output axi_req_t axi_req_data_o,
            input axi_resp_t axi_resp_data_i
            );

    // Internal wires for CV32E41P core (instructions)
    logic        instr_req_o,
    logic        instr_gnt_i,
    logic        instr_rvalid_i,
    logic [31:0] instr_addr_o,
    logic [31:0] instr_rdata_i,

    obi_req_t                obi_req_instr;
    obi_resp_t               obi_resp_instr;

    // Internal wires for CV32E41P core (data)
    logic        data_req_o,
    logic        data_gnt_i,
    logic        data_rvalid_i,
    logic        data_we_o,
    logic [3:0]  data_be_o,
    logic [31:0] data_addr_o,
    logic [31:0] data_wdata_o,
    logic [31:0] data_rdata_i,
    obi_req_t                obi_req_data;
    obi_resp_t               obi_resp_data;

    // 1. Instantiate the Bare-Metal CV32E41P Core
    cv32e41p_core #(
        parameter PULP_XPULP          =  0,  // PULP ISA Extension (incl. custom CSRs and hardware loop, excl. p.elw)
        parameter PULP_CLUSTER = 0,  // PULP Cluster interface (incl. p.elw)
        parameter FPU = 0,  // Floating Point Unit (interfaced via APU interface)
        parameter Zcea = 0,  // 
        parameter Zceb = 0,  // 
        parameter Zcec = 0,  // 
        parameter Zcee = 0,  // 
        parameter ZFINX = 0,  // Float-in-General Purpose registers
        parameter NUM_MHPMCOUNTERS = 1
    ) i_cv32e41p_core (
        // Clock and Reset
        .clk_i(clk),
        .rst_ni(resetn),

        .pulp_clock_en_i(1'b0),  // PULP clock enable (only used if PULP_CLUSTER = 1)
        .scan_cg_en_i(1'b0),  // Enable all clock gates for testing

        // Core ID, Cluster ID, debug mode halt address and boot address are considered more or less static
        .boot_addr_i(32'h0000_0000),
        .mtvec_addr_i(),
        .dm_halt_addr_i(),
        .hart_id_i(32'h0),
        .dm_exception_addr_i(),

        // Instruction memory interface
        .instr_req_o(instr_req_o),
        .instr_gnt_i(instr_gnt_i),
        .instr_rvalid_i(instr_rvalid_i),
        .instr_addr_o(instr_addr_o),
        .instr_rdata_i(instr_rdata_i),

        // Data memory interface
        .data_req_o(data_req_o),
        .data_gnt_i(data_gnt_i),
        .data_rvalid_i(data_rvalid_i),
        .data_we_o(data_we_o),
        .data_be_o(data_be_o),
        .data_addr_o(data_addr_o),
        .data_wdata_o(data_wdata_o),
        .data_rdata_i(data_rdata_i),

        // apu-interconnect
        // handshake signals
        .apu_req_o(apu_req_o),
        .apu_gnt_i(apu_gnt_i),
        // request channel
        .apu_operands_o(apu_operands_o),
        .apu_op_o(apu_op_o),
        .apu_flags_o(apu_flags_o),
        // response channel
        .apu_rvalid_i(apu_rvalid_i),
        .apu_result_i(apu_result_i),
        .apu_flags_i(apu_flags_i),

        // Interrupt inputs
        .irq_i(irq_i),
        .irq_ack_o(irq_ack_o),
        .irq_id_o(irq_id_o),

        // Debug Interface
        .debug_req_i(debug_req_i),
        .debug_havereset_o(debug_havereset_o),
        .debug_running_o(debug_running_o),
        .debug_halted_o(debug_halted_o),

        // CPU Control Signals
        .fetch_enable_i(fetch_enable_i),
        .core_sleep_o(core_sleep_o)
    )

    // 2. Pack pins into PULP OBI Structs 
    always_comb begin
        // Pack OBI request pins into PULP OBI Structs
        // For instructions interface
        obi_req_instr = '0;
        obi_req_instr.req = instr_req_o;
        obi_req_instr.a.addr = instr_addr_o;
        // For data interface
        obi_req_data = '0;
        obi_req_data.req = data_req_o;
        obi_req_data.a.we = data_we_o;
        obi_req_data.a.be = data_be_o;
        obi_req_data.a.addr = data_addr_o;
        obi_req_data.a.wdata = data_wdata_o;

    end

    // Pack OBI response pins into PULP OBI Structs
    // For instructions interface
    assign obi_resp_instr.gnt = instr_gnt_i;
    assign obi_resp_instr.rvalid = instr_rvalid_i;
    assign obi_resp_instr.r.rdata = instr_rdata_i;
    // For data interface
    assign obi_resp_data.gnt = data_gnt_i;
    assign obi_resp_data.rvalid = data_rvalid_i;
    assign obi_resp_data.r.rdata = data_rdata_i; 

    // 3. Instantiate OBI to AXI converter
    // For instructions interface
    obi_to_axi #(
        // parameters

    ) i_obi_to_axi_instr(
        // ports
        .clk_i(clk),
        .rst_ni(resetn),

        .obi_req_i(obi_req_instr),
        .obi_rsp_o(obi_resp_instr),
        .user_i(),

        .axi_req_o(axi_req_instr_o),
        .axi_rsp_i(axi_rsp_instr_i),

        // Signals for manual user reassignment of response
        .axi_rsp_channel_sel(), // [ATOP , WE]
        .axi_rsp_b_user_o(),
        .axi_rsp_r_user_o(),
        .obi_rsp_user_i() // If unused tie to '0

    )

    // For data interface
    obi_to_axi #(
        // parameters

    ) i_obi_to_axi_data(
        // ports
        .clk_i(clk),
        .rst_ni(resetn),

        .obi_req_i(obi_req_data),
        .obi_rsp_o(obi_resp_data),
        .user_i(),

        .axi_req_o(axi_req_data_o),
        .axi_rsp_i(axi_rsp_data_i),

        // Signals for manual user reassignment of response
        .axi_rsp_channel_sel(), // [ATOP , WE]
        .axi_rsp_b_user_o(),
        .axi_rsp_r_user_o(),
        .obi_rsp_user_i() // If unused tie to '0

    )


endmodule