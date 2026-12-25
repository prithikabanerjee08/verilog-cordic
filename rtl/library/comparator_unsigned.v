`timescale 1ns/1ps

module comparator_unsigned(
    input [3:0] A,
    input [3:0] B,
    output greater
);

wire [3:0] difference;
wire carry;
subtractor comp(.A(A), .B(B), .difference(difference), .carry(carry));

assign greater = (carry) & (|difference);

endmodule