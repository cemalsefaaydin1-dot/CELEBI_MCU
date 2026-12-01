`timescale 1ns/1ps

module tb_uart_rx;
    localparam int CLKS_PER_BIT = 10;

    logic       clk;
    logic       rst_n;
    logic       tx_start;
    logic [7:0] tx_data;
    logic       tx_pin;
    logic       tx_busy;

    logic       rx_pin;
    logic [7:0] rx_data;
    logic       rx_valid;
    logic       frame_err;
    logic       force_bad_stop;

    // Yalnızca STOP bit süresi (10 clock) boyunca hattı 0'a zorlar
    assign rx_pin = force_bad_stop ? 1'b0 : tx_pin;

    uart_tx_lab #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_pin(tx_pin),
        .tx_busy(tx_busy)
    );

    uart_rx_lab #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk(clk),
        .rst_n(rst_n),
        .rx_pin(rx_pin),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .frame_err(frame_err)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic send_and_observe(input logic [7:0] d, input bit bad_stop, input string label);
        bit saw_valid;
        bit saw_err;
        logic [7:0] captured_data;

        saw_valid     = 1'b0;
        saw_err       = 1'b0;
        captured_data = 8'h00;

        @(negedge clk);
        tx_data  = d;
        tx_start = 1'b1;
        @(posedge clk);
        @(negedge clk);
        tx_start = 1'b0;

        if (bad_stop) begin
            // 1 start + 8 data bit = 9 bit (90 clock) sonra STOP biti başlar
            repeat (9 * CLKS_PER_BIT) @(posedge clk);
            @(negedge clk);
            force_bad_stop = 1'b1;
            repeat (CLKS_PER_BIT) @(posedge clk);
            @(negedge clk);
            force_bad_stop = 1'b0;
        end

        for (int i = 0; i < 130; i++) begin
            @(posedge clk);
            if (rx_valid) begin
                saw_valid     = 1'b1;
                captured_data = rx_data;
            end
            if (frame_err) begin
                saw_err = 1'b1;
            end
        end

        // Hat boşta (1) yerleşsin
        repeat (15) @(posedge clk);

        $display("%s | captured=0x%02h saw_valid=%b saw_err=%b",
                 label, captured_data, saw_valid, saw_err);
    endtask

    initial begin
        rst_n          = 1'b0;
        tx_start       = 1'b0;
        tx_data        = 8'h00;
        force_bad_stop = 1'b0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        send_and_observe(8'h96, 1'b0, "Test 1 (0x96)");
        send_and_observe(8'hA5, 1'b1, "Test 2 (Bad STOP)");
        send_and_observe(8'h96, 1'b0, "Test 3 (Recovery 0x96)");

        $finish;
    end
endmodule