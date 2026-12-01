`timescale 1ns/1ps

module tb_uart_c03_full;
    localparam int CLKS_PER_BIT = 10;

    logic       clk;
    logic       rst_n;
    logic       tx_start;
    logic [7:0] tx_data;
    logic       tx_pin;
    logic       tx_busy;

    logic [7:0] rx_data;
    logic       rx_valid;
    logic       frame_err;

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
        .rx_pin(tx_pin),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .frame_err(frame_err)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task automatic pulse_start(input logic [7:0] d);
        @(negedge clk);
        tx_data  = d;
        tx_start = 1'b1;
        @(posedge clk);
        @(negedge clk);
        tx_start = 1'b0;
    endtask

    initial begin
        $dumpfile("build/uart_c03.vcd");
        $dumpvars(0, tb_uart_c03_full);

        rst_n    = 1'b0;
        tx_start = 1'b0;
        tx_data  = 8'h00;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // 1) Arka arkaya iki bayt (0xA5 ve 0x96)
        pulse_start(8'hA5);
        repeat (105) @(posedge clk);
        pulse_start(8'h96);
        repeat (115) @(posedge clk);
        $display("Back-to-back son rx_data=0x%02h frame_err=%b", rx_data, frame_err);

        // 2) tx_busy=1 iken yeni tx_start darbesi
        pulse_start(8'h5A);
        repeat (15) @(posedge clk);
        $display("Busy iken tx_busy=%b -> yeni start (0x3C) gonderiliyor", tx_busy);
        pulse_start(8'h3C);
        repeat (220) @(posedge clk);
        $display("Busy sonrasi rx_data=0x%02h frame_err=%b", rx_data, frame_err);

        // 3) Cerceve ortasinda reset (rst_n = 0)
        pulse_start(8'h96);
        repeat (35) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b0;
        repeat (3) @(posedge clk);
        $display("Reset sirasinda tx_busy=%b rx_valid=%b frame_err=%b", tx_busy, rx_valid, frame_err);

        @(negedge clk);
        rst_n = 1'b1;
        repeat (5) @(posedge clk);
        $finish;
    end
endmodule