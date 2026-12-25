`timescale 1ns/1ps

module cordic_sin_cos(
    input [7:0] angle_in,
    input clk,
    input reset,
    output reg [11:0] sin_out,
    output reg [11:0] cos_out,
    output reg done
);

parameter CYCLES = 14;

reg signed [17:0] x;
reg signed [17:0] y;
reg signed [17:0] z;
reg [3:0] i;
reg finished;

reg signed [17:0] atan_value;

always @(*) begin
   case (i)
      4'd0:    atan_value = 18'sd32768;
      4'd1:    atan_value = 18'sd19344;
      4'd2:    atan_value = 18'sd10221;
      4'd3:    atan_value = 18'sd5188;
      4'd4:    atan_value = 18'sd2604;
      4'd5:    atan_value = 18'sd1303;
      4'd6:    atan_value = 18'sd652;
      4'd7:    atan_value = 18'sd326;
      4'd8:    atan_value = 18'sd163;
      4'd9:    atan_value = 18'sd81;
      4'd10:   atan_value = 18'sd41;
      4'd11:   atan_value = 18'sd20;
      4'd12:   atan_value = 18'sd10;
      4'd13:   atan_value = 18'sd5;
      default: atan_value = 18'sd0;
   endcase
end

// Round to the nearest output step, then keep the result inside 0..4095
wire signed [17:0] x_round = (x + 18'sd8) >>> 4;
wire signed [17:0] y_round = (y + 18'sd8) >>> 4;

wire [11:0] x_sat = (x_round < 0)    ? 12'd0    :
                    (x_round > 4095) ? 12'd4095 : x_round[11:0];
wire [11:0] y_sat = (y_round < 0)    ? 12'd0    :
                    (y_round > 4095) ? 12'd4095 : y_round[11:0];

always @(posedge clk) begin
   if (reset) begin
       x <= 18'sd39797;              // K * 65536
       y <= 18'sd0;
       z <= {2'b00, angle_in, 8'd0}; // angle * 256
       i <= 0;
       done <= 0;
       finished <= 0;
   end
   else begin
       done <= 0;                    // default: done is low
       if (i < CYCLES) begin
          if (z >= 0) begin
             x <= x - (y >>> i);
             y <= y + (x >>> i);
             z <= z - atan_value;
          end
          else begin
             x <= x + (y >>> i);
             y <= y - (x >>> i);
             z <= z + atan_value;
          end
          i <= i + 1;
       end
       else if (!finished) begin
          cos_out <= x_sat;
          sin_out <= y_sat;
          done <= 1;                 // high for this one cycle only
          finished <= 1;
       end
   end
end

endmodule