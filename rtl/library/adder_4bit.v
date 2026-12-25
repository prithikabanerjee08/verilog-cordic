`timescale 1ns/1ps

module adder_4bit(
    input [3:0]A, 
    input [3:0]B,
    output [3:0]S, 
    output C
);

wire C0, C1, C2;

full_adder fa1(A[0], B[0], 1'b0, S[0], C0);
full_adder fa2(A[1], B[1], C0, S[1], C1);
full_adder fa3(A[2], B[2], C1, S[2], C2);
full_adder fa4(A[3], B[3], C2, S[3], C);

endmodule