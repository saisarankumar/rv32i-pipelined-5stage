module debouncer_tb; 
    localparam int SIM_WAIT_CYCLES = 5;

    logic clk = 1'b0;
    logic button_in;
    logic button_out;

    always #5 clk = ~clk;

    debouncer #(
        .WAIT_CYCLES(SIM_WAIT_CYCLES)
    ) debouncer_dut (
        .clk(clk),
        .button_in(button_in),
        .button_out(button_out)
    );

    initial begin 
        button_in = 1'b0;
        repeat (2) @(posedge clk);

        $display("Starting Test 1: Glitch rejection...");

        // Bounce 1: high for 2 cycles
        button_in = 1'b1;
        repeat (2) @(posedge clk);

        // Bounce back to 0 for 1 cycle
        button_in = 1'b0;
        repeat (1) @(posedge clk);

        // Bounce 2: high for 2 cycles
        button_in = 1'b1;
        repeat (2) @(posedge clk);

        // Back to 0 for 2 cycles
        button_in = 1'b0;
        repeat (2) @(posedge clk);

        // Check that the debouncer rejected all those glitches!
        if (button_out !== 1'b0) begin
            $error("TEST 1 FAILED: Glitch caused button_out to trigger!");
            $finish;
        end else begin
            $display("Test 1 Passed: Glitches successfully rejected.");
        end

        $display("Starting Test 2: Valid press...");

        button_in = 1'b1;
        repeat (SIM_WAIT_CYCLES + 3) @(posedge clk);

        if (button_out !== 1'b1) begin 
            $error("TEST 2 FAILED: button_out did not go HIGH after stable press!");
            $finish;
        end else begin 
            $display("Test 2 Passed: Valid press registered.");
        end

        $display("Starting Test 3: Release with bouncing...");

        // Quick bounce: goes to 0 for 1 cycle, then back to 1 for 1 cycle
        button_in = 1'b0;
        repeat (1) @(posedge clk);
        button_in = 1'b1;
        repeat (1) @(posedge clk);

        // Finally stays at 0 solidly:
        button_in = 1'b0;
        repeat (SIM_WAIT_CYCLES + 3) @(posedge clk);

        // Now button_out MUST be back to 0!
        if (button_out !== 1'b0) begin
            $error("TEST 3 FAILED: button_out did not go LOW after release!");
            $finish;
        end else begin
            $display("Test 3 Passed: Valid release registered.");
        end

        $display("\n==========================================");
        $display("  *** ALL DEBOUNCER TESTS PASSED! ***");
        $display("==========================================\n");
        $finish;
    end
endmodule