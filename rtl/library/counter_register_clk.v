`timescale 1ns/1ps

module counter_register_clk(
    input clk,
    input reset,
    input [3:0] B,
    output [3:0] sum, 
    output carry
);

reg[3:0] counter;
wire [3:0] next_count;

adder_4bit increment(.A(counter), .B(4'b0001), .S(next_count), .C());

always @(posedge clk) begin
  if (reset)
    counter <= 4'b0000;
  else
    counter <= next_count;
end

adder_4bit add(.A(counter), .B(B), .S(sum), .C(carry));

endmodule