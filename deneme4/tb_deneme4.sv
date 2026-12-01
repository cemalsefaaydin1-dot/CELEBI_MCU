module tb_deneme4;
    logic A, B, S, Cout;

    deneme4 dut (.*);

    initial begin
        $monitor("t=%0t | A=%b B=%b -> S=%b Cout=%b", $time, A, B, S, Cout);
        A = 1'b0; B = 1'b0; #10;
        A = 1'b0; B = 1'b1; #10;
        A = 1'b1; B = 1'b0; #10;
        A = 1'b1; B = 1'b1; #10;
        $finish;
    end
endmodule