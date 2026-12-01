module deneme3_tb ();
logic A, B;
logic alarm_out, error_out;
deneme3 deneme3_inst(.*);

initial begin
    A = 1'b0; B = 1'b0; #10;
     A = 1'b0; B = 1'b1; #10;
     A = 1'b1; B = 1'b0; #10;
     A = 1'b1; B = 1'b1; #10;
     $finish;
end
endmodule