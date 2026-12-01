module deneme4(
    input logic A,
    input logic B,
    output logic S,
    output logic Cout 
);
logic w1, w2, w3, w4, w1c;  

nand(w1, A, A);
nand(w2, B, B);
nand(w3, w1, B);    
nand(w4, w2, A);
nand(S, w3, w4);
endmodule