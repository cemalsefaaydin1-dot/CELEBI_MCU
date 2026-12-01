`timescale 1ns/1ps

module tb_timer;

    logic        clk;
    logic        rst_n;
    logic        en;
    logic        wr_en;
    logic [15:0] addr;
    logic [31:0] wdata;
    logic [31:0] pre_val;
    logic [31:0] period_val;
    logic        event_flag;
    logic [31:0] rdata;

    timer dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .en         (en),
        .wr_en      (wr_en),
        .addr       (addr),
        .wdata      (wdata),
        .pre_val    (pre_val),
        .period_val (period_val),
        .event_flag (event_flag),
        .rdata      (rdata)
    );

    always #5 clk = ~clk;

    initial begin
        clk        = 1'b0;
        rst_n      = 1'b0;
        en         = 1'b0;
        wr_en      = 1'b0;
        addr       = 16'h0000;
        wdata      = 32'd0;
        pre_val    = 32'd2;
        period_val = 32'd1;

        $dumpfile("build/timer.vcd");
        $dumpvars(0, tb_timer);

        repeat (2) @(posedge clk);
        #1;
        rst_n = 1'b1;

        #1;
        en = 1'b1;

        repeat (8) @(posedge clk);
        #1;
        $display("[T=%0t] Bekleme sonrasi -> event_flag = %b (beklenen: 1)", $time, event_flag);
        if (event_flag !== 1'b1) begin
            $display("HATA: event_flag 1 olmadi!");
            $fatal(1);
        end

        en = 1'b0;
        repeat (3) @(posedge clk);
        #1;
        $display("[T=%0t] en=0 iken -> event_flag = %b", $time, event_flag);

        @(negedge clk);
        wr_en = 1'b1;
        addr  = 16'h0008;
        wdata = 32'h0000_0000;
        @(posedge clk);
        #1;
        wr_en = 1'b0;
        $display("[T=%0t] W1C'ye 0 yazildiktan sonra -> event_flag = %b (beklenen: 1)", $time, event_flag);
        if (event_flag !== 1'b1) begin
            $display("HATA: 0 yazilinca event_flag silinmemeliydi!");
            $fatal(1);
        end

        @(negedge clk);
        wr_en = 1'b1;
        addr  = 16'h0008;
        wdata = 32'h0000_0001;
        @(posedge clk);
        #1;
        wr_en = 1'b0;
        $display("[T=%0t] W1C'ye 1 yazildiktan sonra -> event_flag = %b (beklenen: 0)", $time, event_flag);
        if (event_flag !== 1'b0) begin
            $display("HATA: 1 yazilinca event_flag temizlenmeliydi!");
            $fatal(1);
        end

        addr = 16'h0000;
        #1;
        $display("[T=%0t] Adres 0x0000 okundu -> rdata = %0d (beklenen: 2)", $time, rdata);

        addr = 16'h0004;
        #1;
        $display("[T=%0t] Adres 0x0004 okundu -> rdata = %0d (beklenen: 1)", $time, rdata);

        $display("TUM TESTLER BASARIYLA GECTI!");
        $finish;
    end

endmodule
