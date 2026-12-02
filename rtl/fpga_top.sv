module fpga_top (
    input  logic        clk,
    input  logic        btn_reset_raw,
    output logic [15:0] led,
    // output logic [31:0] seg7_digits,
    output logic        uart_tx_pin
);
    logic cpu_clk;
    logic [31:0] seg7_digits;

    clk_divider #(
        .INPUT_FREQ(100_000_000),
        .OUTPUT_FREQ(10_000_000)
    ) clk_div_inst (
        .clk_in(clk),
        .clk_out(cpu_clk)
    );

    logic reset_clean;

    debouncer debouncer_inst (
        .clk(clk),
        .button_in(btn_reset_raw),
        .button_out(reset_clean)
    );

    cpu_top cpu_inst (
        .clk(cpu_clk),
        .reset(reset_clean),
        .led(led),
        .seg7_digits(seg7_digits),
        .uart_tx_pin(uart_tx_pin)
    );
endmodule