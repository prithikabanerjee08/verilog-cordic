`timescale 1ns/1ps

module subtractor(
    input [3:0] A,
    input [3:0] B,
    output [3:0] difference,
    output carry
);

wire [3:0] B_comp;
wire carry_comp;
wire carry_add;

twos_complement t1(.X(B), .X_comp(B_comp), .carry(carry_comp));
adder_4bit subtract(.A(A), .B(B_comp), .S(difference), .C(carry_add));
assign carry = carry_comp | carry_add;
   
endmodule