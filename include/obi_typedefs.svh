// obi_typesdef.svh
`ifndef OBI_TYPEDEFS_SVH
`define OBI_TYPEDEFS_SVH

`include "obi/typedef.svh"
import obi_pkg::*;
import obi_conf_CT::*;

/// The default OBI bus config.
localparam obi_cfg_t myConf = ObiCustomConfig;

// Slave-Side Types (Local Memory Interface)
`OBI_TYPEDEF_ALL(obi_slv, myConf);
typedef obi_slv_req_t  obi_slv_req_t;
typedef obi_slv_rsp_t  obi_slv_rsp_t;

// Master-Side Types (CPU CV32E41P Interface)
`OBI_TYPEDEF_ALL(obi_mst, myConf);
typedef obi_mst_req_t  obi_mst_req_t;
typedef obi_mst_rsp_t  obi_mst_rsp_t;

// OBI req and resp types for the bridge
`OBI_TYPEDEF_ALL(obi, myConf);
typedef obi_req_t  obi_req_t;
typedef obi_rsp_t  obi_rsp_t;
