`timescale 1ns/1ps

module lookup_table(
    input [3:0] index,
    output reg [3:0] prime
);

always @(*) begin
   case (index)
      4'd0: prime = 4'd2;
      4'd1: prime = 4'd3;
      4'd2: prime = 4'd5;
      4'd3: prime = 4'd7;
      4'd4: prime = 4'd11;
      4'd5: prime = 4'd13;
      default: prime = 4'd0;   // 6-15 are invalid; 0 is not a prime
   endcase
end

endmodule