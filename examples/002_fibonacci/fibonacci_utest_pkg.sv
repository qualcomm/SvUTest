// Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
// SPDX-License-Identifier: BSD-3-Clause-Clear

`include "svutest_defines.svh"

package fibonacci_utest_pkg;
    import svutest_pkg::*;
    
    class fibonacci_utest_blob extends if_blob;
        valid_data_ready_injector#(logic[7:0]) m_in_injector;
        valid_data_ready_extractor#(logic[31:0]) m_out_extractor;
        
        function new (
            virtual svutest_test_ctrl_if.target vif_test_ctrl,
            virtual svutest_dut_ctrl_if.driver vif_dut_ctrl,
            virtual svutest_req_payload_rsp_if#(logic[7:0]).driver vif_in,
            virtual svutest_req_payload_rsp_if#(logic[31:0]).target vif_out
        );
            super.new(vif_test_ctrl, vif_dut_ctrl);
            
            m_in_injector = new(vif_in);
            m_out_extractor = new(vif_out);
            
            this.add(m_in_injector);
            this.add(m_out_extractor);
        endfunction
    endclass
    
    /// 0 numbers
    class fibonacci_utest_0 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_0");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(0);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 0)
        endfunction
    endclass
    
    /// 1 number
    class fibonacci_utest_1 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_1");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(1);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 1)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
        endfunction
    endclass
    
    /// 2 numbers
    class fibonacci_utest_2 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_2");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(2);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 2)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
        endfunction
    endclass
    
    /// 3 number
    class fibonacci_utest_3 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_3");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(3);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 3)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
            `SVUTEST_ASSERT_EQ(out_queue[2], 1)
        endfunction
    endclass
    
    /// 5 numbers
    class fibonacci_utest_5 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_5");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(5);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 5)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
            `SVUTEST_ASSERT_EQ(out_queue[2], 1)
            `SVUTEST_ASSERT_EQ(out_queue[3], 2)
            `SVUTEST_ASSERT_EQ(out_queue[4], 3)
        endfunction
    endclass
    
    /// 8 numbers
    class fibonacci_utest_8 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_8");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(8);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 8)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
            `SVUTEST_ASSERT_EQ(out_queue[2], 1)
            `SVUTEST_ASSERT_EQ(out_queue[3], 2)
            `SVUTEST_ASSERT_EQ(out_queue[4], 3)
            `SVUTEST_ASSERT_EQ(out_queue[5], 5)
            `SVUTEST_ASSERT_EQ(out_queue[6], 8)
            `SVUTEST_ASSERT_EQ(out_queue[7], 13)
        endfunction
    endclass
    
    /// Sequence of 0 followed by 2
    class fibonacci_utest_0_2 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_0_2");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(0);
            blob.m_in_injector.put(2);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 2)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
        endfunction
    endclass
    
    /// Sequence of 1 followed by 5
    class fibonacci_utest_1_5 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_1_5");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(1);
            blob.m_in_injector.put(5);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 6)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 0)
            `SVUTEST_ASSERT_EQ(out_queue[2], 1)
            `SVUTEST_ASSERT_EQ(out_queue[3], 1)
            `SVUTEST_ASSERT_EQ(out_queue[4], 2)
            `SVUTEST_ASSERT_EQ(out_queue[5], 3)
        endfunction
    endclass
    
    /// Sequence of 2 followed by 0 followed by 3
    class fibonacci_utest_2_0_3 extends test_case;
        function new (fibonacci_utest_blob blob);
            super.new(blob, "fibonacci_utest_2_0_3");
        endfunction
        
        function void populate ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            
            blob.m_in_injector.put(2);
            blob.m_in_injector.put(0);
            blob.m_in_injector.put(3);
        endfunction
        
        function void check ();
            fibonacci_utest_blob blob = `SVUTEST_GET_BLOB(fibonacci_utest_blob);
            logic [31:0] out_queue [$] = blob.m_out_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(out_queue.size(), 5)
            
            `SVUTEST_ASSERT_EQ(out_queue[0], 0)
            `SVUTEST_ASSERT_EQ(out_queue[1], 1)
            `SVUTEST_ASSERT_EQ(out_queue[2], 0)
            `SVUTEST_ASSERT_EQ(out_queue[3], 1)
            `SVUTEST_ASSERT_EQ(out_queue[4], 1)
        endfunction
    endclass
endpackage
