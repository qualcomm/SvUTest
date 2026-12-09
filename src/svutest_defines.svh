// Copyright (c) Qualcomm Technologies, Inc. and/or its subsidiaries.
// SPDX-License-Identifier: BSD-3-Clause-Clear

`ifndef SVUTEST_DEFINES_SVH
`define SVUTEST_DEFINES_SVH

/// Instantiate test_case for test_top
`define SVUTEST(test_top, test_case)                                                \
    svutest_test_ctrl_if i_``test_case`` ();                                        \
    test_top#(test_case) u_``test_top``_``test_case`` (i_``test_case``);

/// Instantiate test_case for test_top with a param
/// test_top needs to support the extra compile-time param
`define SVUTEST_PARAM(test_top, test_case, param)                                   \
    svutest_test_ctrl_if i_``test_case``_``param`` ();                              \
    test_top#(test_case, param) u_``test_top``_``test_case``_``param`` (i_``test_case``_``param``);

/// Generic assertion
`define SVUTEST_ASSERT(expr)                                                        \
    begin                                                                           \
        if (expr) begin                                                             \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT failed\033[0m";                 \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT failed";                                  \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Expr == 0x%0h\n",                     \
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr));                                                            \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left equal to right
`define SVUTEST_ASSERT_EQ(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) === (expr_right)) begin                                     \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_EQ failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_EQ failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected == 0x%0h\n",\
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left not equal to right
`define SVUTEST_ASSERT_NE(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) !== (expr_right)) begin                                     \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_NE failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_NE failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected != 0x%0h\n",\
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left less than right
`define SVUTEST_ASSERT_LT(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) < (expr_right)) begin                                       \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_LT failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_LT failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected < 0x%0h\n", \
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left greater than right
`define SVUTEST_ASSERT_GT(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) > (expr_right)) begin                                       \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_GT failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_GT failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected > 0x%0h\n", \
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left less than or equal to right
`define SVUTEST_ASSERT_LE(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) <= (expr_right)) begin                                      \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_LE failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_LE failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected <= 0x%0h\n",\
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

/// Assert if left greater than or equal to right
`define SVUTEST_ASSERT_GE(expr_left, expr_right)                                    \
    begin                                                                           \
        if ((expr_left) >= (expr_right)) begin                                      \
            this.m_pass_count++;                                                    \
        end else begin                                                              \
            string msg_str;                                                         \
            if ($test$plusargs("svutest_color")) begin                              \
                msg_str = "\033[0;31mSVUTEST_ASSERT_GE failed\033[0m";              \
            end else begin                                                          \
                msg_str = "SVUTEST_ASSERT_GE failed";                               \
            end                                                                     \
            $write("%12t | %0s> %0s: %0s,%0d: Actual == 0x%0h, expected >= 0x%0h\n",\
                $time, m_test_name, msg_str, `__FILE__, `__LINE__,                  \
                (expr_left), (expr_right));                                         \
            this.m_fail_count++;                                                    \
        end                                                                         \
    end

`define SVUTEST_CAST(to_type, from_obj)                                             \
    svutest_pkg::cast#(to_type)::get(from_obj)

`define SVUTEST_GET_BLOB(to_type)                                                   \
    svutest_pkg::cast#(to_type)::get(m_blob)

`endif
