`include "axi/typedef.svh"
`include "obi/typedef.svh"
`include "obi_typedefs.svh"
import obi_pkg::*;

module obi_ram_module #(
                        /// The OBI configuration for all ports.
                        parameter obi_conf_CT::obi_cfg_t ObiCfg    = obi_conf_CT::ObiCustomConfig,
                        parameter int unsigned	AddrWidth = 32,
                        parameter int unsigned	DataWidth = 64,
                        parameter int unsigned	IdWidth = 8,
                        parameter int unsigned	MemDepth = 1024,
                        parameter	InitFile = "", // <-- Add parameter here
                        parameter type	obi_req_t = logic,
                        parameter type	obi_rsp_t = logic
                        ) (
                           input  logic	   clk_i,
                           input  logic	   rst_ni,
                           // OBI-CV32E41P Data Slave Interface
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
   // Internal Signals (Bridge to SRAM)
   // ---------------------------
   obi_req_t obi_req;
   obi_rsp_t obi_resp;
   logic				mem_req;
   logic				mem_gnt;
   logic [ObiCfg.AddrWidth-1:0]     mem_addr;
   logic [ObiCfg.DataWidth-1:0]		mem_wdata;
   logic [(ObiCfg.DataWidth/8)-1:0]		mem_be;
   logic				mem_we;
   logic				mem_rvalid;
   logic [ObiCfg.DataWidth-1:0]		mem_rdata;

   // Initialize signals to prevent X propagation at startup
   initial begin
      mem_req    = 1'b0;
      //mem_gnt    = 1'b1; // Keeping your grant tied high
      mem_addr   = '0;
      mem_wdata  = '0;
      mem_be   = '0;
      mem_we     = 1'b0;
      mem_rvalid = 1'b0;
      mem_rdata  = '0;
      mem_atop   = '0;
   end

   assign mem_gnt = 1'b1;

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
            .req_o    (mem_req),
            .we_o     (mem_we),
            .addr_o   (mem_addr),
            .wdata_o  (mem_wdata),
            .be_o     (mem_be),
            .gnt_i    (mem_gnt),
            .rdata_i  (mem_rdata)
            );


   sram_behavioral #(
		     .DataWidth (ObiCfg.DataWidth),
		     .MemDepth  (MemDepth),
		     .InitFile  (InitFile) // <-- Pass parameter down here
		     ) i_sram (
			       .clk_i    (clk_i),
			       .rst_ni   (rst_ni),
			       .req_i    (mem_req),
			       .we_i     (mem_we),
			       .addr_i   (mem_addr[11:3]), // Map OBI byte-address to word-index
			       .wdata_i  (mem_wdata),
			       .be_i     (mem_be),
			       .rvalid_o (mem_rvalid),
			       .rdata_o  (mem_rdata),
//			       .gnt_o    (mem_gnt)
			       );
endmodule
