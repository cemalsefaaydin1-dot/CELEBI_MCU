`timescale 1ns/1ps

module tb_uart_tx;
    localparam int CLKS_PER_BIT = 10;

    logic       clk;
    logic       rst_n;
    logic       tx_start;
    logic [7:0] tx_data;
    logic       tx_pin;
    logic       tx_busy;
    int         cycle_cnt;

    uart_tx_lab #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_pin(tx_pin),
        .tx_busy(tx_busy)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cycle_cnt <= 0;
        else
            cycle_cnt <= cycle_cnt + 1;
    end

    task automatic send_byte(input logic [7:0] data);
        int start_cyc;
        @(negedge clk);
        tx_data  = data;
        tx_start = 1'b1;
        @(posedge clk);
        start_cyc = cycle_cnt;
        @(negedge clk);
        tx_start = 1'b0;
        tx_data  = 8'h00; // Giriş değişse de yakalanan verinin korunduğunu sınar

        @(posedge clk);
        wait (tx_busy == 1'b0);
        @(posedge clk);
        $display("Byte 0x%02h bitti | gecen clock = %0d", data, cycle_cnt - start_cyc);
    endtask

    initial begin
        rst_n    = 1'b0;
        tx_start = 1'b0;
        tx_data  = 8'h00;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        send_byte(8'hA5);
        repeat (10) @(posedge clk);
        send_byte(8'h96);

        repeat (10) @(posedge clk);
        $finish;
    end
endmodule