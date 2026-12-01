`timescale 1ns/1ps

module gpio (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        wr_en,        // Yazma sinyali
    input  logic [3:0]  wstrb,        // Yazma bayt maskesi (Write Strobe)
    input  logic [15:0] addr,         // Adres ofseti (+0x00 ODR, +0x04 IDR)
    input  logic [31:0] wdata,        // Yazılacak veri
    input  logic [15:0] ext_pin_i,    // Dış dünyadan gelen ham giriş pinleri
    output logic [31:0] rdata         // Okuma verisi
);

    // İç yazmaçlar ve senkronizatörlar
    logic [15:0] odr;                 // Çıkış Veri Yazmacı (Output Data Register)
    logic [15:0] idr_sync0, idr_sync1;// Çift flip-flop giriş senkronizatörleri

    // 1. ODR (Çıkış) Yazma Mantığı (Bayt Maskesi / WSTRB Destekli)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            odr <= 16'h0000;
        end else if (wr_en && (addr == 16'h0000)) begin
            // WSTRB [0] düşük baytı (bit 7:0), WSTRB [1] üst baytı (bit 15:8) korur/günceller
            if (wstrb[0]) odr[7:0]   <= wdata[7:0];
            if (wstrb[1]) odr[15:8]  <= wdata[15:8];
        end
    end

    // 2. IDR (Giriş) Çift Flip-Flop Senkronizatörü (Metastabilitesiz Okuma)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idr_sync0 <= 16'h0000;
            idr_sync1 <= 16'h0000;
        end else begin
            idr_sync0 <= ext_pin_i;   // 1. Aşama örnekleme
            idr_sync1 <= idr_sync0;   // 2. Aşama kararlı hale getirme
        end
    end

    // 3. Okuma Mültiplexer Mantığı (MMIO Okuma)
    always_comb begin
        unique case (addr)
            16'h0000: rdata = {16'h0000, odr};       // ODR oku
            16'h0004: rdata = {16'h0000, idr_sync1};  // Senkronize IDR oku
            default:  rdata = 32'h0000_0000;
        endcase
    end

endmodule


