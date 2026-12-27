package obi_conf_CT
    import obi_pkg::*;
    // --- Widths ---
  localparam int unsigned TB_ADDR_W   = 32;
  localparam int unsigned TB_DATA_W   = 64;

    function automatic obi_cfg_t obi_custom_cfg(int unsigned AddrWidth, int unsigned DataWidth,
    int unsigned IdWidth, obi_optional_cfg_t OptionalCfg);
    obi_custom_cfg = '{
      UseRReady:          1'b0,
      CombGnt:            1'b0,
      AddrWidth:     AddrWidth,
      DataWidth:     DataWidth,
      IdWidth:         IdWidth,
      Integrity:          1'b0,
      BeFull:             1'b1,
      OptionalCfg: OptionalCfg
    };
    endfunction

    /// The default OBI bus config.
    localparam obi_cfg_t ObiCustomConfig = obi_custom_cfg(TB_ADDR_W, TB_DATA_W, 1, ObiMinimalOptionalConfig);

endpackage