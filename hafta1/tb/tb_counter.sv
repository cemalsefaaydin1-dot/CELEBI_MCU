`timescale 1ns/1ps

module tb_counter;
    logic       clk;
    logic       rst_n;
    logic       en;
    logic       up_down;
    logic [3:0] count;

    counter dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .en      (en),
        .up_down (up_down),
        .count   (count)
    );

    // 10 ns periyotlu saat sinyali (100 MHz)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/counter.vcd");
        $dumpvars(0, tb_counter);

        clk     = 0;
        rst_n   = 0;
        en      = 0;
        up_down = 1;

        $display("--- 4-Bit Sayac Testi Basliyor ---");

        // 1. Reset testi
        #12;
        if (count !== 4'd0) $fatal(1, "HATA: Reset sonrasi count 0 olmali, gelen=%0d", count);
        $display("BASARILI: Reset -> count = %0d", count);

        // 2. Yukari sayma testi (3 saat cevrimi)
        rst_n   = 1;
        en      = 1;
        up_down = 1;
        repeat (3) @(posedge clk);
        #1;
        if (count !== 4'd3) $fatal(1, "HATA: 3 adim yukari sayma 3 olmali, gelen=%0d", count);
        $display("BASARILI: 3 adim yukari sayma -> count = %0d", count);

        // 3. Enable = 0 iken degeri koruma testi
        en = 0;
        repeat (2) @(posedge clk);
        #1;
        if (count !== 4'd3) $fatal(1, "HATA: en=0 iken count sabit kalmali, gelen=%0d", count);
        $display("BASARILI: en=0 iken deger korundu -> count = %0d", count);

        // 4. Asagi sayma testi (2 saat cevrimi)
        en      = 1;
        up_down = 0;
        repeat (2) @(posedge clk);
        #1;
        if (count !== 4'd1) $fatal(1, "HATA: 2 adim asagi sayma 1 olmali, gelen=%0d", count);
        $display("BASARILI: 2 adim asagi sayma -> count = %0d", count);

        $display("--- Tum Sayac Testleri Basariyla Gecti (PASS) ---");
        $finish;
    end
endmodule
