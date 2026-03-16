// Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
// SPDX-License-Identifier: BSD-3-Clause-Clear

`include "svutest_defines.svh"

package floatmul_utest_pkg;
    import svutest_pkg::*;
    import floatmul_pkg::*;
    
    /// Interface blob for all test-cases of floatmul
    class floatmul_utest_blob extends if_blob;
        valid_data_ready_injector#(float32_t) m_a_injector;
        valid_data_ready_injector#(float32_t) m_b_injector;
        valid_data_ready_extractor#(float32_t) m_o_extractor;
        
        function new (
            virtual svutest_test_ctrl_if.target vif_test_ctrl,
            virtual svutest_dut_ctrl_if.driver vif_dut_ctrl,
            virtual svutest_req_payload_rsp_if#(float32_t).driver vif_a,
            virtual svutest_req_payload_rsp_if#(float32_t).driver vif_b,
            virtual svutest_req_payload_rsp_if#(float32_t).target vif_o
        );
            super.new(vif_test_ctrl, vif_dut_ctrl);
            
            m_a_injector = new(vif_a);
            m_b_injector = new(vif_b);
            m_o_extractor = new(vif_o);
            
            this.add(m_a_injector);
            this.add(m_b_injector);
            this.add(m_o_extractor);
        endfunction
    endclass
    
    /// A = 0, B = 0
    class floatmul_utest_0_0 extends test_case;
        function new (floatmul_utest_blob blob);
            super.new(blob, "floatmul_utest_0_0");
        endfunction
        
        function void populate ();
            floatmul_utest_blob blob;
            $cast(blob, m_blob);
            
            blob.m_a_injector.put('{ sign: 1'b0, exponent: '0, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: '0, mantissa: '0 });
        endfunction
        
        function void check ();
            floatmul_utest_blob blob = cast#(floatmul_utest_blob)::get(m_blob);
            float32_t queue [$] = blob.m_o_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(queue.size(), 1)
            
            `SVUTEST_ASSERT_EQ(queue[0], '1)
        endfunction
    endclass
    
    /// Sequence of 9 input pairs
    /// (A, B) =
    ///     (0, 0) => (0, 1) => (0, 2) =>
    ///     (1, 0) => (1, 1) => (1, 2) =>
    ///     (2, 0) => (2, 1) => (2, 2)
    class floatmul_utest_012_012 extends test_case;
        function new (floatmul_utest_blob blob);
            super.new(blob, "floatmul_utest_012_012");
        endfunction
        
        function void populate ();
            floatmul_utest_blob blob = `SVUTEST_CAST(floatmul_utest_blob, m_blob);
            
            blob.m_a_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
            blob.m_a_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
            
            blob.m_b_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent:  '0, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 127, mantissa: '0 });
            blob.m_b_injector.put('{ sign: 1'b0, exponent: 128, mantissa: '0 });
        endfunction
        
        function void check ();
            floatmul_utest_blob blob = `SVUTEST_GET_BLOB(floatmul_utest_blob);
            float32_t queue [$] = blob.m_o_extractor.get_queue();
            
            `SVUTEST_ASSERT_EQ(queue.size(), 9)
            
            `SVUTEST_ASSERT_EQ(queue[0], float32_t'{ sign: 0, exponent:   0, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[1], float32_t'{ sign: 0, exponent:   0, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[2], float32_t'{ sign: 0, exponent:   0, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[3], float32_t'{ sign: 0, exponent:   0, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[4], float32_t'{ sign: 0, exponent: 127, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[5], float32_t'{ sign: 0, exponent: 128, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[6], float32_t'{ sign: 0, exponent:   0, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[7], float32_t'{ sign: 0, exponent: 128, mantissa: 0 })
            `SVUTEST_ASSERT_EQ(queue[8], float32_t'{ sign: 0, exponent: 129, mantissa: 0 })
        endfunction
    endclass
endpackage
