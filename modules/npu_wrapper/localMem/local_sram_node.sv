`include "axi/typedef.svh"
`include "obi_typedef.svh"

import obi_pkg::*;

module shared_ram_module #(
                         // The OBI configuration for all ports.
                         parameter obi_conf_CT::obi_cfg_t ObiCfg    = obi_conf_CT::ObiCustomConfig,
                         parameter int unsigned	AddrWidth = 32,
                         parameter int unsigned	DataWidth = 64,
                         parameter int unsigned	IdWidth = 8,
                         parameter int unsigned	MemDepth = 1024,
                         parameter	InitFile = "", // <-- Add parameter here
                         parameter type	axi_req_t = logic,
                         parameter type	axi_resp_t = logic
                        ) (
                           input logic	 clk_i,
                           input logic	 rst_ni,
                           // AXI Slave Interface
                           input	 axi_req_t axi_req_i,
                           output axi_resp_t axi_resp_o,

                           // OBI Slave Interface
                           input	 logic         obi_req_i,
                           output logic         gnt_o,
                           output logic         rvalid_o,
                           input  logic         we_i,
                           input  logic [ 3:0]  be_i,
                           input  logic [AddrWidth-1:0]  addr_i,
                           input  logic [DataWidth-1:0]  wdata_i,
                           output logic [DataWidth-1:0]  rdata_o,


                           // Status
                           output logic busy_o
                           );

   // ---------------------------
   // Internal Signals (Bridge to SRAM) for AXI
   // ---------------------------
   logic				mem_req;
   logic				mem_gnt;
   logic [AddrWidth-1:0]		mem_addr;
   logic [DataWidth-1:0]		mem_wdata;
   logic [(DataWidth/8)-1:0]		mem_strb;
   logic				mem_we;
   logic				mem_rvalid;
   logic [DataWidth-1:0]		mem_rdata;
   axi_pkg::atop_t           mem_atop;

   // ---------------------------
   // Internal Signals (Bridge to SRAM) for OBI
   // ---------------------------
   obi_req_t obi_req;
   obi_rsp_t obi_resp;
   logic				obi_mem_req;
   logic				obi_mem_gnt;
   logic [ObiCfg.AddrWidth-1:0]     obi_mem_addr;
   logic [ObiCfg.DataWidth-1:0]		obi_mem_wdata;
   logic [(ObiCfg.DataWidth/8)-1:0]		obi_mem_be;
   logic				obi_mem_we;
   logic				obi_mem_rvalid;
   logic [ObiCfg.DataWidth-1:0]		obi_mem_rdata;

   // Initialize signals to prevent X propagation at startup
   initial begin
      mem_req    = 1'b0;
      //mem_gnt    = 1'b1; // Keeping your grant tied high
      mem_addr   = '0;
      mem_wdata  = '0;
      mem_strb   = '0;
      mem_we     = 1'b0;
      mem_rvalid = 1'b0;
      mem_rdata  = '0;
      mem_atop   = '0;

      // OBI signals
      obi_mem_req    = 1'b0;
      obi_mem_addr   = '0;
      obi_mem_wdata  = '0;
      obi_mem_be     = '0;
      obi_mem_we     = 1'b0;
      obi_mem_rvalid = 1'b0;
      obi_mem_rdata  = '0;
   end

   assign mem_gnt = 1'b1;
   assign obi_mem_gnt = 1'b1;

   // Pack the OBI request into a struct for the bridge
   assign obi_req.req = obi_req_i;
   assign obi_req.a.we = we_i;
   assign obi_req.a.be = be_i;
   assign obi_req.a.addr = addr_i;
   assign obi_req.a.wdata = wdata_i;
   // Unpack the OBI response from the bridge
   assign gnt_o = obi_resp.gnt;
   assign rvalid_o = obi_resp.rvalid;
   assign rdata_o = obi_resp.r.rdata;
   // ---------------------------
   // AXI to Memory Bridge
   // ---------------------------
   // Translates AXI handshakes into simple SRAM req/gnt/rvalid
   axi_to_mem #(
		.AddrWidth  (AddrWidth),
		.DataWidth  (DataWidth),
		.IdWidth    (IdWidth),
		.NumBanks   (1),
		.axi_req_t  (axi_req_t),
		.axi_resp_t (axi_resp_t)
		) i_bridge (
			    .clk_i          (clk_i),
			    .rst_ni         (rst_ni),
			    .busy_o         (busy_o),
			    .axi_req_i      (axi_req_i),
			    .axi_resp_o     (axi_resp_o),
			    .mem_req_o      (mem_req),
			    .mem_gnt_i      (mem_gnt),
			    .mem_addr_o     (mem_addr),
			    .mem_wdata_o    (mem_wdata),
			    .mem_strb_o     (mem_strb),
			    .mem_atop_o     (mem_atop),
			    .mem_we_o       (mem_we),
			    .mem_rvalid_i   (mem_rvalid),
			    .mem_rdata_i    (mem_rdata)
			    );

   // ---------------------------
   // OBI to Memory Bridge
   // ---------------------------
   // Translates OBI handshakes into simple SRAM req/gnt/rvalid
   obi_sram_shim #(
      /// The OBI configuration for all ports.
      .ObiCfg     (ObiCfg),
      /// The request struct for all ports.
      .obi_req_t  (obi_req_t),
      /// The response struct for all ports.
      .obi_rsp_t  (obi_resp_t)
   ) i_obi_bridge (
            .clk_i    (clk_i),
            .rst_ni   (rst_ni),
            .obi_req_i(obi_req),
            .obi_rsp_o(obi_resp),
            .req_o    (obi_mem_req),
            .we_o     (obi_mem_we),
            .addr_o   (obi_mem_addr),
            .wdata_o  (obi_mem_wdata),
            .be_o     (obi_mem_be),
            .gnt_i    (obi_mem_gnt),
            .rdata_i  (obi_mem_rdata)
            );

   // SRAM controller for axi side
   sram_behavioral #(
		     .DataWidth (DataWidth),
		     .MemDepth  (MemDepth),
		     .InitFile  (InitFile) // <-- Pass parameter down here
   ) i_axi_sram_behav (
			       .clk_i    (clk_i),
			       .rst_ni   (rst_ni),
			       .req_i    (mem_req),
			       .we_i     (mem_we),
			       .addr_i   (mem_addr[11:3]), // Map AXI byte-address to word-index
			       .wdata_i  (mem_wdata),
			       .be_i     (mem_strb),
			       .rvalid_o (mem_rvalid),
			       .rdata_o  (mem_rdata)
			       );

   // SRAM controller for obi side
   sram_behavioral #(
           .DataWidth (ObiCfg.DataWidth),
           .MemDepth  (MemDepth),
           .InitFile  (InitFile)
   ) i_obi_sram_behav (
               .clk_i    (clk_i),
               .rst_ni   (rst_ni),
               .req_i    (obi_mem_req),
               .we_i     (obi_mem_we),
               .addr_i   (obi_mem_addr[11:3]),
               .wdata_i  (obi_mem_wdata),
               .be_i     (obi_mem_be),
               .rvalid_o (obi_mem_rvalid),
               .rdata_o  (obi_mem_rdata)
               );
endmodule
