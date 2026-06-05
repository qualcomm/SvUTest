# SvUTest: A Unit Testing Framework in SystemVerilog

SystemVerilog Unit Testing Framework (SvUTest) is an open source framework for performing rapid sanity testing of lightweight hardware modules in SystemVerilog. This project is inspired by [CppUTest](https://cpputest.github.io/), [Google Test](https://google.github.io/googletest) and UVM.

SvUTest enables rapid test development with inbuilt support for interface protocols like valid-ready and credit-data, in addition to concurrent regressions and consolidation of regression status. The framework is meant to help RTL designers ensure the basic sanity of small designs whose outputs can be predicted for a given set of inputs. It's not a replacement for UVM based verification.

## Branches

main: Primary development branch

## Requirements

Installing and compiling SvUTest requires:
* Linux
* Git
* Make
* A SystemVerilog-compatible simulator

## Installation instructions

SvUTest can be downloaded by running:
```
git clone https://github.com/qualcomm/SvUTest
```

Installation can be done by:
```
cd SvUTest
make install INSTALL_DIR=/path/to/install/dir
```

Uninstallation or removal can be done by a straightforward deletion of the folder.

## Usage

### Design under test

Let's say we need to test a module that multiplies two floating point numbers:

```systemverilog
package floatmul_pkg;
    typedef struct packed {
        logic           sign;
        logic [7:0]     exponent;
        logic [23:0]    mantissa;
    } float32_t;
endpackage

module floatmul
    import floatmul_pkg::*;
(
    input  logic        clk,
    input  logic        rst,
    output logic        busy,
    
    input  logic        a_valid,
    input  float32_t    a_data,
    output logic        a_ready,
    
    input  logic        b_valid,
    input  float32_t    b_data,
    output logic        b_ready,
    
    output logic        o_valid,
    output float32_t    o_data,
    input  logic        o_ready
);
    // Implementation
    
    a_ready = /* .. */;
    b_ready = /* .. */;
    
    o_valid = /* .. */;
    o_data = /* .. */
endmodule
```

### Test top

We start by creating a `test_top` module which has a single interface port of type `svutest_test_ctrl_if.target` and a single type parameter `T_test_case`. It instantiates the DUT, creates an interface blob and calls the `run()` method of `T_test_case`:

```systemverilog
module floatmul_utest_top
    import floatmul_pkg::*;
    import floatmul_utest_pkg::*;
#(
    type T_test_case = bit              // Test case
)(
    svutest_test_ctrl_if.target tc      // Test control from the regress suite
);
    // DUT control. Injects clock + rst, and collects test-done
    svutest_dut_ctrl_if dc ();
    
    // Input and output interfaces to DUT
    svutest_req_payload_rsp_if#(float32_t) a (dc.clk, dc.rst);
    svutest_req_payload_rsp_if#(float32_t) b (dc.clk, dc.rst);
    svutest_req_payload_rsp_if#(float32_t) o (dc.clk, dc.rst);
    
    logic busy;
    
    // Instantiate the DUT
    floatmul u_fmul (
        .clk        (dc.clk),
        .rst        (dc.rst),
        .busy       (busy),
        
        .a_valid    (a.req),
        .a_data     (a.req_payload),
        .a_ready    (a.rsp),
        
        .b_valid    (b.req),
        .b_data     (b.req_payload),
        .b_ready    (b.rsp),
        
        .o_valid    (o.req),
        .o_data     (o.req_payload),
        .o_ready    (o.rsp)
    );
    
    // Set this signal once the test is done
    always_comb dc.done = ~(a.req | b.req | o.req | busy);
    
    initial begin
        // Instantiate the interface blob while passing to it the test_ctrl 
        // and dut_ctrl ifs, along with other inputs and output. Instantiate
        // the test case and pass it the blob. Finally call run().
        floatmul_utest_blob blob = new(tc, dc, a, b, o);
        T_test_case test = new(blob);
        test.run();
    end
endmodule
```

### Interface blob

Before the test top is set up, we need to create an interface blob class per DUT, derived from `svutest_pkg::if_blob`, that accepts and stores the test_ctrl, dut_ctrl and other interfaces:

```systemverilog
class floatmul_utest_blob extends svutest_pkg::if_blob;
    valid_data_ready_injector#(float32_t) m_a_injector;     // Built-in injector for valid-ready protocol (input a)
    valid_data_ready_injector#(float32_t) m_b_injector;     // Injector for input b
    valid_data_ready_extractor#(float32_t) m_o_extractor;   // Extractor for output o
    
    function new (
        virtual svutest_test_ctrl_if.target vif_test_ctrl,              // Test Ctrl
        virtual svutest_dut_ctrl_if.driver vif_dut_ctrl,                // Dut Ctrl
        virtual svutest_req_payload_rsp_if#(float32_t).driver vif_a,    // a
        virtual svutest_req_payload_rsp_if#(float32_t).driver vif_b,    // b
        virtual svutest_req_payload_rsp_if#(float32_t).target vif_o     // o
    );
        // Pass test-ctrl and dut_ctrl to svutest_pkg::if_blob::new()
        super.new(vif_test_ctrl, vif_dut_ctrl);
        
        // Create injectors and extractors
        m_a_injector = new(vif_a);
        m_b_injector = new(vif_b);
        m_o_extractor = new(vif_o);
        
        // And register them with the blob
        this.add(m_a_injector);
        this.add(m_b_injector);
        this.add(m_o_extractor);
    endfunction
endclass
```

### Test case

The next step is to create a test case class per input-output pattern, derived from `svutest_pkg::test_case`:

```systemverilog
class floatmul_utest_0_0 extends svutest_pkg::test_case;
    function new (floatmul_utest_blob blob);
        // Pass the blob and a test name to the base. Test name can be hard-wired here
        super.new(blob, "floatmul_utest_0_0");
    endfunction
    
    // Override the populate() virtual function to set up the transaction
    // that will be injected per interface. This is a function that is
    // run once before actual simulation
    function void populate ();
        // Access the interface blob and do a cast
        floatmul_utest_blob blob;
        $cast(blob, m_blob);
        
        blob.m_a_injector.put('{ sign: 1'b0, exponent: '0, mantissa: '0 });
        blob.m_b_injector.put('{ sign: 1'b0, exponent: '0, mantissa: '0 });
    endfunction
    
    // Override the check() virtual function to check the number of
    // outputs emitted and the expectation of each output
    function void check ();
        // A convenience macro to access the blob
        floatmul_utest_blob blob = `SVUTEST_GET_BLOB(floatmul_utest_blob);
        // Get the extractor's internal queue
        float32_t queue [$] = blob.m_o_extractor.get_queue();
        
        // Check the number of entries emitted from the output
        `SVUTEST_ASSERT_EQ(queue.size(), 1)
        // Check the first entry
        `SVUTEST_ASSERT_EQ(queue[0], '1)
    endfunction
endclass
```

### Regression top

The last step is to create a top module that instantiates the test cases and runs them:

```systemverilog
module regress_top;
    import svutest_pkg::*;
    import floatmul_utest_pkg::*;
    import fibonacci_utest_pkg::*;
    
    // Create the test_ctrl interface
    svutest_test_ctrl_if i_floatmul_utest_0_0 ();
    // Instantiate the test_top while passing the test_ctrl interface
    floatmul_utest_top#(floatmul_utest_0_0) u_floatmul_utest_0_0 (i_floatmul_utest_0_0);
    
    // Another test case, using a macro that does the above in one line
    `SVUTEST(floatmul_utest_top, floatmul_utest_012_012)
    
    // Test cases for a different DUT
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_0)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_1)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_2)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_3)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_5)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_8)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_0_2)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_1_5)
    `SVUTEST(fibonacci_utest_top, fibonacci_utest_2_0_3)
    
    initial begin
        // Create a test-list
        test_list list = new();
        
        // Add the test cases to the list by passing the interfaces to add()
        list.add(i_floatmul_utest_0_0);     
        list.add(i_floatmul_utest_012_012);
        list.add(i_fibonacci_utest_0);
        list.add(i_fibonacci_utest_1);
        list.add(i_fibonacci_utest_2);
        list.add(i_fibonacci_utest_3);
        list.add(i_fibonacci_utest_5);
        list.add(i_fibonacci_utest_8);
        list.add(i_fibonacci_utest_0_2);
        list.add(i_fibonacci_utest_1_5);
        list.add(i_fibonacci_utest_2_0_3);
        
        // Run all tests in the test list
        list.run();
    end
endmodule
```

### Output

The `run()` task of `test_list` outputs one line of summary per test case, showing the number of assertions that failed in that test case. A complete summary will be printed at the end. Any failure from `SVUTEST_ASSERT_EQ` macros will get printed in additional lines:

```
        7000 | floatmul_utest_0_0> SVUTEST_ASSERT_EQ failed: /../SvUTest/examples/001_floatmul/floatmul_utest_pkg.sv,55: Actual == 0x0, expected == 0x1
        7000 | floatmul_utest_0_0> COMPLETE. Assertions: 1/2 [FAIL]
        7000 | fibonacci_utest_0> COMPLETE. Assertions: 1/1 [PASS]
        7000 | fibonacci_utest_1> COMPLETE. Assertions: 2/2 [PASS]
        7000 | fibonacci_utest_2> COMPLETE. Assertions: 3/3 [PASS]
        8000 | fibonacci_utest_3> COMPLETE. Assertions: 4/4 [PASS]
        8000 | fibonacci_utest_0_2> COMPLETE. Assertions: 3/3 [PASS]
       10000 | fibonacci_utest_5> COMPLETE. Assertions: 6/6 [PASS]
       11000 | fibonacci_utest_1_5> COMPLETE. Assertions: 7/7 [PASS]
       11000 | fibonacci_utest_2_0_3> COMPLETE. Assertions: 6/6 [PASS]
       13000 | fibonacci_utest_8> COMPLETE. Assertions: 9/9 [PASS]
       15000 | floatmul_utest_012_012> SVUTEST_ASSERT_EQ failed: /../SvUTest/examples/001_floatmul/floatmul_utest_pkg.sv,102: Actual == 0x7f000000, expected == 0x0
       15000 | floatmul_utest_012_012> SVUTEST_ASSERT_EQ failed: /../SvUTest/examples/001_floatmul/floatmul_utest_pkg.sv,104: Actual == 0x7f000000, expected == 0x80000000
       15000 | floatmul_utest_012_012> SVUTEST_ASSERT_EQ failed: /../SvUTest/examples/001_floatmul/floatmul_utest_pkg.sv,105: Actual == 0x80000000, expected == 0x0
       15000 | floatmul_utest_012_012> SVUTEST_ASSERT_EQ failed: /../SvUTest/examples/001_floatmul/floatmul_utest_pkg.sv,107: Actual == 0x80000000, expected == 0x81000000
       15000 | floatmul_utest_012_012> COMPLETE. Assertions: 6/10 [FAIL]
       15000 | Status: FAIL | Total: 11, Unresponsive: 0, Timeout: 0, Unchecked: 0, Fail: 2, Pass: 9
```

The consolidated summary in the last line of the output `15000 | Status: ... Pass: 9` tells the user how many tests out of total passed, failed, hung or failed to run.

## Compiling and running

SvUTest framework contains 2 source files:
```
src/svutest_if.sv
src/svutest_pkg.sv
```
and 7 header files defined under src:
```
src/svutest_defines.svh
src/svutest_core.svh
src/svutest_extractor.svh
src/svutest_if_blob.svh
src/svutest_injector.svh
src/svutest_test.svh
src/svutest_testlist.svh
```

SvUTest does not provide compiler binaries or wrappers around standard EDA vendor tools. Building the project must be done manually by compiling the two source files in the order shown above, with the header files picked up automatically by adding `SvUTest/src` to the include path, along with your project files, using a SystemVerilog simulator. A typical command-line invocation looks like:

```
<simulator> <include-path-flag> /install_path/SvUTest/src /install_path/SvUTest/src/svutest_if.sv /install_path/SvUTest/src/svutest_pkg.sv <test_files>
```

`<simulator>` and `<include-path-flag>` should be replaced with the equivalents for your EDA tool, `<test_files>` need to be replaced with the list of your own test files (DUT, test top, blob, test cases and regression top).

## Documentation

See [guide.md](doc/guide.md) for more information.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Getting in contact

* [Report an Issue on GitHub](../../issues)
* [Open a Discussion on GitHub](../../discussions)
* [E-mail us](mailto:quic-nvettuva@quicinc.com) for general questions

## License

SvUTest is licensed under the [BSD-3-Clause-Clear License](https://spdx.org/licenses/BSD-3-Clause-Clear.html). See [LICENSE.txt](LICENSE.txt) for the full license text.
