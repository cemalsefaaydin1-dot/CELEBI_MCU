# CELEBI_MCU

Bu depo, SystemVerilog / Verilog öğrenme çalışmaları ve dijital tasarım ders
ödevlerini tek bir yapıda toplar. Her hafta veya deneme klasörü bağımsız bir
tasarımı ve ilgili testbench dosyalarını içerir.

## Depo İçeriği

| Klasör | İçerik |
|---|---|
| `hafta1/` | 4-bit ALU, GPIO kaydı ve testbenchleri |
| `hafta2/` | Prescaler ve periyot tabanlı zamanlayıcı tasarımı |
| `hafta3/` | UART verici, alıcı ve 8N1 tam entegrasyon testi |
| `deneme/` | İlk örnek tasarım ve basit testbench denemeleri |
| `deneme2/` | İkinci örnek tasarım çalışması |
| `deneme3/` | Üçüncü örnek tasarım ve testbench |
| `deneme4/` | Dördüncü örnek tasarım ve testbench |

## Tasarım Özeti

### Hafta 1

- `hafta1/rtl/alu.sv`: İki 4-bit giriş ve 2-bit işlem seçicisiyle toplama,
  AND, OR ve XOR işlemlerini gerçekleştiren kombinasyonel ALU.
- `hafta1/rtl/gpio.sv`: Yazma stroblarıyla güncellenen 16-bit çıkış yazmacı
  (ODR) ve iki aşamalı senkronizasyon kullanan 16-bit giriş yazmacı (IDR).
- `hafta1/tb/tb_alu.sv`: ALU testleri.
- `hafta1/tb/tb_gpio.sv`: GPIO kayıt yazma, okuma ve senkronizasyon testleri.

### Hafta 2

- `hafta2/rtl/timer.sv`: Etkinleştirme, prescaler, periyot sayacı, olay bayrağı
  ve W1C (Write-1-to-Clear) temizleme desteği olan zamanlayıcı.
- `hafta2/tb/tb_timer.sv`: Zamanlayıcının çalışmasını doğrulayan testbench.

### Hafta 3

- `hafta3/rtl/uart_tx_lab.sv`: Veriyi idle-start-data-stop (8N1) çerçevesine
  dönüştüren UART verici.
- `hafta3/rtl/uart_rx_lab.sv`: UART hattını örnekleyen, veri ve frame hata
  bilgisini üreten alıcı.
- `hafta3/tb/tb_uart_c03_full.sv`: TX ile RX arasındaki uçtan uca iletişimi
  doğrulayan tam test.
- `hafta3/evidence/C03/`: UART kanıtları; çalışma logu ve VCD çıktısı.

C03 çalışmasında saat frekansı 1 MHz ve baud hızı 100.000 olarak
tanımlanmıştır. 1 bit 10 saat çevrimi; start, 8 veri, stop dahil tam 8N1
çerçevesi 100 saat çevrimidir.

## Dizin Düzeni

Haftalık klasörler genellikle aşağıdaki düzeni izler:

```text
haftaX/
  rtl/       Donanım tanımlama dosyaları (.sv/.v)
  tb/        Simülasyon testbench dosyaları
  build/     Derleyici ve simülatör çıktıları
  evidence/  Çalıştırma logları, dalga biçimleri veya kanıtlar
```

## Gereksinimler

Kullanılan araçlara göre aşağıdakiler gerekebilir:

- Icarus Verilog veya Verilator
- iverilog / vvp
- Git
- GTKWave (VCD dalga dosyalarını incelemek için)

## Örnek Çalıştırma

Hafta 1 ALU simülasyonunu Icarus Verilog ile derlemek için:

```sh
iverilog -g2012 -s tb_alu -o build/alu_sim hafta1/rtl/alu.sv hafta1/tb/tb_alu.sv
vvp build/alu_sim
```

Hafta 3 UART uçtan uca simülasyonunu derlemek için:

```sh
iverilog -g2012 -s tb_uart_c03_full \
  -o build/uart_c03_sim \
  hafta3/rtl/uart_tx_lab.sv \
  hafta3/rtl/uart_rx_lab.sv \
  hafta3/tb/tb_uart_c03_full.sv
vvp build/uart_c03_sim
```

Simülatör `build/uart_c03.vcd` dalga dosyası üretiyorsa GTKWave ile açın:

```sh
gtkwave build/uart_c03.vcd
```
