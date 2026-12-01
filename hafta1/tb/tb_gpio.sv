`timescale 1ns/1ps

module tb_gpio;
    logic        clk;
    logic        rst_n;
    logic        wr_en;
    logic [3:0]  wstrb;
    logic [15:0] addr;
    logic [31:0] wdata;
    logic [15:0] ext_pin_i;
    logic [31:0] rdata;

    // DUT (Device Under Test - Test Edilen Cihaz) Bağlantısı
    gpio dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .wstrb(wstrb),
        .addr(addr),
        .wdata(wdata),
        .ext_pin_i(ext_pin_i),
        .rdata(rdata)
    );

    // Saat (Clock) Üreteci: Her 5 nanosaniyede bir terslenir (100 MHz)
    always #5 clk = ~clk;

    initial begin
        // Başlangıç değerleri
        clk = 0;
        rst_n = 0;
        wr_en = 0;
        wstrb = 4'b0000;
        addr = 16'h0000;
        wdata = 32'h0;
        ext_pin_i = 16'h5678; // Dış pinlere örnek veri verelim

        #12;
        rst_n = 1; // Reseti kaldır
        #10;

        // 1. Test: ODR yazmacına tam kelime yazma (0x1234)
        @(negedge clk);
        wr_en = 1;
        wstrb = 4'b0011; // 16-bit için düşük 2 bayt aktif (bayt 0 ve bayt 1)
        addr  = 16'h0000;
        wdata = 32'h00001234;
        
        @(negedge clk);
        wr_en = 0;
        #10;

        // 2. Test: WSTRB (Bayt Maskeleme) Testi
        // Eski değer 0x1234. Sadece düşük baytı 0xCD yapıp üst baytı (0x12) koruyacağız.
        // Beklenen sonuç: 0x12CD
        @(negedge clk);
        wr_en = 1;
        wstrb = 4'b0001; // Yalnızca WSTRB[0] (en düşük bayt) aktif!
        addr  = 16'h0000;
        wdata = 32'h0000ABCD; // Yazılmak istenen veri, ama sadece düşük bayt işleme girecek
        
        @(negedge clk);
        wr_en = 0;
        #10;

        // 3. Test: IDR Okuma Testi (Senkronize giriş pini)
        @(negedge clk);
        wr_en = 0;
        addr  = 16'h0004; // IDR adresi
        #20;

        $display("--- GPIO Testi Tamamlandi ---");
        $finish;
    end

endmodule

