`timescale 1ns/1ps

module tb_alu;
    reg [3:0] a;
    reg [3:0] b;
    reg [1:0] op;
    wire [3:0] y;

    alu uut (
        .a(a),
        .b(b),
        .op(op),
        .y(y)
    );

    initial begin
        $display("--- ALU Testi Basliyor ---");

        // Test 1: Toplama (2 + 3 = 5)
        a = 4'd2; b = 4'd3; op = 2'b00; #10;
        if (y !== 4'd5) $fatal(1, "HATA: Toplama basarisiz! Gelen=%0d, Beklenen=5", y);
        else $display("BASARILI: 2 + 3 = %0d", y);

        // Test 2: Bitwise AND (12 & 10 -> 1100 & 1010 = 1000 [8])
        a = 4'b1100; b = 4'b1010; op = 2'b01; #10;
        if (y !== 4'b1000) $fatal(1, "HATA: AND basarisiz! Gelen=%b, Beklenen=1000", y);
        else $display("BASARILI: 1100 & 1010 = %b", y);

        // Test 3: Bitwise OR (5 | 3 -> 0101 | 0011 = 0111 [7])
        a = 4'b0101; b = 4'b0011; op = 2'b10; #10;
        if (y !== 4'b0111) $fatal(1, "HATA: OR basarisiz! Gelen=%b, Beklenen=0111", y);
        else $display("BASARILI: 0101 | 0011 = %b", y);

        // Test 4: Bitwise XOR (6 ^ 3 -> 0110 ^ 0011 = 0101 [5])
        a = 4'b0110; b = 4'b0011; op = 2'b11; #10;
        if (y !== 4'b0101) $fatal(1, "HATA: XOR basarisiz! Gelen=%b, Beklenen=0101", y);
        else $display("BASARILI: 0110 ^ 0011 = %b", y);

        $display("--- Tum ALU Testleri Basariyla Gecti (PASS) ---");
        $finish;
    end
endmodule

