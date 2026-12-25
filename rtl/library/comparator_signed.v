`timescale 1ns/1ps

module comparator_signed(
    input [3:0] A,
    input [3:0] B,
    output greater
);

wire [3:0]difference;
subtractor comp(.A(A), .B(B), .difference(difference), .carry());

wire signA=A[3];
wire signB=B[3];

wire condition1= (~signA) & signB;

wire non_zero=|difference;

wire condition2=(signA == signB) & (~difference[3]) & non_zero;

assign greater = condition1 | condition2;

endmodule