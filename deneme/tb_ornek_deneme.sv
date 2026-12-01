`timescale 1ns/1ps
module tb_ornek_deneme;
    logic A, B, C;
    logic F;
    deneme1 dut (.A(A), .B(B), .C(C), .F(F));
    initial begin
        for (int i = 0; i < 8; i++) begin
            {A, B, C} = i[2:0];
            #1;
            $display("A=%b B=%b C=%b -> F=%b", A, B, C, F);
        end
        $finish;
    end
endmodule
