module deneme2(
input logic A,
input logic B,  
input logic C,
output logic F
);
logic w1, w2;
xnor(w1,A,B);
and(w2,A,C);
or(F,w1,w2);

endmodule