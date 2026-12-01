# C03 Kanıt Özeti (UART 8N1)

- **Parametreler:** CLK = 1 MHz, baud = 100.000, 1 bit = 10 clock, 10-bit 8N1 çerçeve = 100 clock (LSB önce).
- **RTL Dosyaları:** `rtl/uart_tx_lab.sv`, `rtl/uart_rx_lab.sv`
- **Testbenchler:** `tb/tb_uart_tx.sv`, `tb/tb_uart_rx.sv`, `tb/tb_uart_c03_full.sv`
- **Çıktılar:** `build/uart_c03.vcd`, `evidence/C03/run.log`
- **Arayüz Notu (G4):** Genel UART tarafında `TXREADY` `~tx_busy` ile eşleşir; hatalı stop bitinde (`stop=0`) `frame_err` üretilir ve geçerli `rx_valid` verilmez.