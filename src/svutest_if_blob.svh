// Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
// SPDX-License-Identifier: BSD-3-Clause-Clear

`ifndef SVUTEST_IF_BLOB_SVH
`define SVUTEST_IF_BLOB_SVH

`include "svutest_core.svh"

virtual class if_blob;
    virtual svutest_test_ctrl_if.target m_vif_test_ctrl;
    virtual svutest_dut_ctrl_if.driver m_vif_dut_ctrl;
    
    protocol m_protocol_queue [$];
    
    function new (
        virtual svutest_test_ctrl_if.target vif_tc,
        virtual svutest_dut_ctrl_if.driver vif_dc
    );
        m_vif_test_ctrl = vif_tc;
        m_vif_dut_ctrl = vif_dc;
        m_protocol_queue = {};
    endfunction
    
    function void add (protocol p);
        m_protocol_queue.push_back(p);
    endfunction
endclass

virtual class cast #(type T = logic);
    static function T get (if_blob b);
        T blob;
        
        $cast(blob, b);
        
        return blob;
    endfunction
endclass

`endif
