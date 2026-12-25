`timescale 1ns/1ps

module twos_complement(
    input [3:0] X,
    output [3:0] X_comp,
    output carry
);

adder_4bit add_one(.A(~X), .B(4'b0001), .S(X_comp), .C(carry));

endmodule