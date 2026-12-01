module timer (                                          // 'timer' adlı donanım modülünün başlangıcı
    input  logic        clk,                            // Sistem saat sinyali (her yükselen kenarda mantık ilerler)
    input  logic        rst_n,                          // Aktif-düşük sıfırlama sinyali (0 olduğunda modül sıfırlanır)
    input  logic        en,                             // Zamanlayıcıyı etkinleştirme sinyali (1: çalışır, 0: duraklatılır)
    input  logic        wr_en,                          // Yazma etkinleştirme sinyali (1 olduğunda yazma işlemi yapılır)
    input  logic [15:0] addr,                           // 16 bitlik yazmaç adres hattı (hangi yazmaca erişileceğini seçer)
    input  logic [31:0] wdata,                          // 32 bitlik yazma veri hattı (yazmaçlara yazılacak veri)
    input  logic [31:0] pre_val,                        // Prescaler (saat bölücü) eşik değeri
    input  logic [31:0] period_val,                     // Periyot sayacı hedef değeri
    output logic        event_flag,                     // Zamanlama olayı gerçekleştiğinde 1 olan durum bayrağı
    output logic [31:0] rdata                           // 32 bitlik okuma veri hattı (okunan yazmaç değerini döndürür)
);                                                      // Port listesinin sonu

    logic [31:0] psc_cnt;                               // Prescaler sayacı (0 ile pre_val arasında sayar)
    logic [31:0] per_cnt;                               // Periyot sayacı (gelen tick darbelerini sayar)
    logic        tick;                                  // Prescaler eşiğine ulaşıldığında 1 çevrimlik darbe üretir
    logic        event_pulse;                           // Periyot hedefine ulaşıldığında 1 çevrimlik olay darbesi üretir

    // 1. Prescaler (Saat Bölücü) bloğu
    always_ff @(posedge clk or negedge rst_n) begin      // Yükselen saat kenarında veya düşen reset kenarında çalışır
        if (!rst_n) begin                               // Reset aktifse (rst_n == 0)
            psc_cnt <= 32'd0;                           // Prescaler sayacını 0'a sıfırla
            tick    <= 1'b0;                            // tick darbesini 0 yap
        end else if (en) begin                          // Zamanlayıcı aktifse (en == 1)
            if (psc_cnt == pre_val) begin               // Prescaler sayacı hedef bölme değerine ulaştıysa
                psc_cnt <= 32'd0;                       // Sayacı 0'a sıfırla
                tick    <= 1'b1;                        // 1 saat çevrimlik tick darbesi üret
            end else begin                              // Henüz pre_val değerine ulaşmadıysa
                psc_cnt <= psc_cnt + 32'd1;             // Prescaler sayacını 1 artır
                tick    <= 1'b0;                        // tick sinyalini 0 tut
            end                                         // İç if-else sonu
        end else begin                                  // Zamanlayıcı pasifse (en == 0, psc_cnt mevcut değerini korur)
            tick <= 1'b0;                               // Pasifken yeni tick darbesi üretme
        end                                             // Dış if-else sonu
    end                                                 // Prescaler always_ff bloğunun sonu

    // 2. Periyot Sayacı ve Zamanlama Darbesi bloğu
    always_ff @(posedge clk or negedge rst_n) begin      // Yükselen saat kenarında veya düşen reset kenarında çalışır
        if (!rst_n) begin                               // Reset aktifse (rst_n == 0)
            per_cnt     <= 32'd0;                       // Periyot sayacını 0'a sıfırla
            event_pulse <= 1'b0;                        // Olay darbesini 0 yap
        end else if (en && tick) begin                  // Zamanlayıcı aktif ve prescaler'dan tick gelmişse
            if (per_cnt == period_val) begin            // Periyot sayacı hedef period_val değerine ulaştıysa
                per_cnt     <= 32'd0;                   // Periyot sayacını 0'a sıfırla
                event_pulse <= 1'b1;                    // Zamanlama olayı gerçekleştiğini bildiren darbeyi 1 yap
            end else begin                              // Henüz period_val değerine ulaşmadıysa
                per_cnt     <= per_cnt + 32'd1;         // Periyot sayacını 1 artır
                event_pulse <= 1'b0;                    // Olay darbesini 0 tut
            end                                         // İç if-else sonu
        end else begin                                  // tick yoksa veya en == 0 ise (per_cnt mevcut değerini korur)
            event_pulse <= 1'b0;                        // Yeni olay darbesi üretme
        end                                             // Dış if-else sonu
    end                                                 // Periyot sayacı always_ff bloğunun sonu

    // 3. Olay Bayrağı ve W1C (Write-1-to-Clear) Temizleme bloğu
    always_ff @(posedge clk or negedge rst_n) begin      // Yükselen saat kenarında veya düşen reset kenarında çalışır
        if (!rst_n) begin                               // Reset aktifse (rst_n == 0)
            event_flag <= 1'b0;                         // Olay bayrağını 0'a çek
        end else if (event_pulse) begin                 // Yeni zamanlama olayı tetiklendiyse (öncelikli)
            event_flag <= 1'b1;                         // Olay bayrağını 1 yap
        end else if (wr_en && (addr == 16'h0008) && wdata[0]) begin // 0x0008 adresine yazma yapılırken bit 0'a '1' yazıldıysa (W1C)
            event_flag <= 1'b0;                         // Olay bayrağını temizle (0 yap)
        end                                             // if-else sonu
    end                                                 // event_flag always_ff bloğunun sonu

    // 4. Okuma Yönlendirme (Kombinasyonel Multiplexer) bloğu
    always_comb begin                                   // Girişler veya adres değiştiğinde anında değerlendirilir
        unique case (addr)                              // Adres değerine göre okunacak veriyi seç
            16'h0000: rdata = pre_val;                  // 0x0000 adresinde prescaler değerini döndür
            16'h0004: rdata = period_val;               // 0x0004 adresinde periyot hedef değerini döndür
            16'h0008: rdata = {31'd0, event_flag};      // 0x0008 adresinde 31 sıfır + event_flag bitini döndür
            default:  rdata = 32'd0;                    // Tanımsız adreslerde 32 bit 0 döndür
        endcase                                         // case bloğunun sonu
    end                                                 // always_comb bloğunun sonu

endmodule                                                 // 'timer' modülünün sonu
