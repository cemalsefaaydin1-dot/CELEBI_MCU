module tb_deneme2;
    logic A, B, C;
    logic F;
    deneme2 deneme2_inst (.A(A), .B(B), .C(C), .F(F));
    initial begin
        A=1'b0; B=1'b0; C=1'b0; #10;
        A=1'b0; B=1'b0; C=1'b1; #10;
        A=1'b0; B=1'b1; C=1'b0; #10;
        A=1'b0; B=1'b1; C=1'b1; #10;
        A=1'b1; B=1'b0; C=1'b0; #10;
        A=1'b1; B=1'b0; C=1'b1; #10;
        A=1'b1; B=1'b1; C=1'b0; #10;
        A=1'b1; B=1'b1; C=1'b1; #10;
$stop;

    end

endmodule