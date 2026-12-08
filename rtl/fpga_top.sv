module fpga_top (
    input  logic        clk,
    input  logic        btn_reset_raw,

    input  logic [2:0] btn,
    input  logic [1:0] sw,
    output logic [3:0] led,
    // output logic [31:0] seg7_digits,
    output logic        uart_tx_pin
);
    logic cpu_clk;
    logic [31:0] seg7_digits;
    logic [15:0] cpu_led;

    clk_divider #(
        .INPUT_FREQ(125_000_000),
        .OUTPUT_FREQ(12_500_000)
    ) clk_div_inst (
        .clk_in(clk),
        .clk_out(cpu_clk)
    );

    logic reset_clean;

    debouncer #(
        .CLK_FREQ(125_000_000)
    ) debouncer_inst (
        .clk(clk),
        .button_in(btn_reset_raw),
        .button_out(reset_clean)
    );

    logic [3:0] por_cnt;
    initial por_cnt = 4'hF;

    always_ff @(posedge cpu_clk) begin 
        if (por_cnt != 4'b0) begin 
            por_cnt <= por_cnt - 1'b1;
        end
    end

    logic sys_reset;
    assign sys_reset = reset_clean | (por_cnt != 4'h0);

    logic [2:0] btn_clean;
    genvar i;
    generate 
        for (i = 0; i < 3; i++) begin : btn_debouncer_isnt
            debouncer #(
                .CLK_FREQ(125_000_000)
            ) btn_debouncer_inst (
                .clk(clk),
                .button_in(btn[i]),
                .button_out(btn_clean[i])
            );
        end
    endgenerate

    logic [1:0] sw_clean;
    genvar j;
    generate 
        for (j = 0; j < 2; j++) begin : sw_debouncer_inst
            debouncer #(
                .CLK_FREQ(125_000_000)
            ) btn_debouncer_inst (
                .clk(clk),
                .button_in(sw[j]),
                .button_out(sw_clean[j])
            );
        end
    endgenerate    

    cpu_top cpu_inst (
        .clk(cpu_clk),
        .reset(sys_reset),
        .gpio_in({sw_clean, btn_clean}),
        .led(cpu_led),
        .seg7_digits(seg7_digits),
        .uart_tx_pin(uart_tx_pin)
    );

    assign led = cpu_led[3:0];
endmodule