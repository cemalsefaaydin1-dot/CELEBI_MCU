module alu(
    input wire [3:0] a,
    input wire [3:0] b,
    input wire [1:0] op,
    output reg [3:0] y
);
    // Kombinasyonel mantık bloğu: Girişler değiştiğinde çıkış anında hesaplanır
    always_comb begin
        case(op)
            2'b00: y = a + b;   // Toplama
            2'b01: y = a & b;   // Bitwise AND
            2'b10: y = a | b;   // Bitwise OR
            2'b11: y = a ^ b;   // Bitwise XOR
            default: y = 4'b0000;
        endcase
    end
endmodule


