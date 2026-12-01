`timescale 1ns/1ps

module deneme3_tb;
    logic A, B;
    logic alarm_out, error_out;

    deneme3 dut (
        .A(A),
        .B(B),
        .alarm_out(alarm_out),
        .error_out(error_out)
    );

    initial begin
        $display("A B | alarm_out error_out");
        A = 1'b0; B = 1'b0; #5; $display("%b %b |     %b         %b", A, B, alarm_out, error_out);
        A = 1'b0; B = 1'b1; #5; $display("%b %b |     %b         %b", A, B, alarm_out, error_out);
        A = 1'b1; B = 1'b0; #5; $display("%b %b |     %b         %b", A, B, alarm_out, error_out);
        A = 1'b1; B = 1'b1; #5; $display("%b %b |     %b         %b", A, B, alarm_out, error_out);
        $finish;
    end
endmodule