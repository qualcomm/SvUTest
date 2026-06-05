// Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
// SPDX-License-Identifier: BSD-3-Clause-Clear

`ifdef SVUTEST_PKG

class extractor #(type T_payload, type T_vif);
    typedef T_payload T_queue [$];
    
    protected logic m_rsp_queue [$];
    protected T_queue m_queue;
    
    protected T_vif m_vif;
    
    function new(T_vif vif);
        m_rsp_queue = {};
        m_queue = {};
        
        m_vif = vif;
    endfunction
    
    function void put(logic value);
        m_rsp_queue.push_back(value);
    endfunction
    
    function T_queue get_queue();
        return m_queue;
    endfunction
endclass

class valid_data_extractor #(type T_payload)
    extends extractor#(T_payload, virtual svutest_req_payload_if#(T_payload).target)
    implements protocol;
    
    function new(T_vif vif);
        super.new(vif);
    endfunction
    
    local task monitor();
        forever begin
            @(posedge m_vif.clk iff (!m_vif.rst && m_vif.req));
            
            m_queue.push_back(m_vif.req_payload);
        end
    endtask
    
    virtual task clear();
        
    endtask
    
    virtual task run();
        this.monitor();
    endtask
endclass

class valid_data_ready_extractor #(type T_payload)
    extends extractor#(T_payload, virtual svutest_req_payload_rsp_if#(T_payload).target)
    implements protocol;
    
    function new(T_vif vif);
        super.new(vif);
    endfunction
    
    local task monitor();
        forever begin
            @(posedge m_vif.clk iff (!m_vif.rst && m_vif.req && m_vif.rsp));
            
            m_queue.push_back(m_vif.req_payload);
        end
    endtask
    
    virtual task clear();
        m_vif.rsp <= 1'b1;
    endtask
    
    virtual task run();
        this.clear();
        
        fork
            this.monitor();
        join_none
        
        forever begin
            wait (m_rsp_queue.size() != 0);
            
            m_vif.rsp <= m_rsp_queue.pop_front();
            
            @(posedge m_vif.clk iff !m_vif.rst);
            
            this.clear();
        end
    endtask
endclass

`endif
