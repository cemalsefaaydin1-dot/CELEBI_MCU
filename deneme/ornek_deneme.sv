module deneme1(
input logic A,
input logic B,
input logic C,
output logic F
);
logic w1,w2,w3,w4,Anot,Bnot,Cnot;

not(Anot,A);
not(Bnot,B);
not(Cnot,C);


and(w1,Anot,Bnot);

and(w2,Cnot,Bnot);

and(w3,Anot,Cnot);

and(w4,A,B,C);


or(F,w1,w2,w3,w4);

endmodule