`timescale 1ns/1ps

module prime_comparator(
    input clk,
    input reset,
    input [3:0] user_input,
    output reg [3:0] index,
    output [3:0] prime,
    output greater
);

wire [3:0] next_index;

adder_4bit increment(.A(index), .B(4'b0001), .S(next_index), .C());

// index steps 0,1,2,3,4,5,0,1,... one step per clock cycle
always @(posedge clk) begin
   if (reset)
      index <= 4'd0;
   else if (index == 4'd5)
      index <= 4'd0;
   else
      index <= next_index;
end

lookup_table l(.index(index), .prime(prime));

comparator_unsigned c(.A(prime), .B(user_input), .greater(greater));

endmodule