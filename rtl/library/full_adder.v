`timescale 1ns/1ps

module full_adder(
    input A,
    input B,
    input C_temp,
    output Sum,
    output Carry
);

assign Sum  = A ^ B ^ C_temp;
assign Carry = (A & B) | (C_temp & (A ^ B));

endmodule