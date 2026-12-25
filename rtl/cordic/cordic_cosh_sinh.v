`timescale 1ns/1ps

module cordic_cosh_sinh(
    input [7:0] angle_in,        
    input clk,
    input reset,
    output reg [11:0] sinh_out,  
    output reg [11:0] cosh_out,  
    output reg done,
    output in_range              
);

parameter CYCLES = 14;

// x, y: 18-bit signed, 65536 = 1.0 (11 output fraction bits + 5 guard bits)
// z:    18-bit signed, 65536 = 1.5708 rad (8 angle bits + 8 fraction bits)
reg signed [17:0] x;
reg signed [17:0] y;
reg signed [17:0] z;
reg [3:0] i;
reg repeated;                    // 1 while doing the second pass of an iteration
reg finished;                    // 1 after the result has been given

assign in_range = (angle_in <= 8'd182);

// atanh(2^-i), where 65536 = 1.5708 rad
reg signed [17:0] atanh_value;
always @(*) begin
   case (i)
      4'd1:    atanh_value = 18'sd22918;
      4'd2:    atanh_value = 18'sd10656;
      4'd3:    atanh_value = 18'sd5243;
      4'd4:    atanh_value = 18'sd2611;
      4'd5:    atanh_value = 18'sd1304;
      4'd6:    atanh_value = 18'sd652;
      4'd7:    atanh_value = 18'sd326;
      4'd8:    atanh_value = 18'sd163;
      4'd9:    atanh_value = 18'sd81;
      4'd10:   atanh_value = 18'sd41;
      4'd11:   atanh_value = 18'sd20;
      4'd12:   atanh_value = 18'sd10;
      4'd13:   atanh_value = 18'sd5;
      4'd14:   atanh_value = 18'sd3;
      default: atanh_value = 18'sd0;
   endcase
end

// Round to the nearest output step, then keep the result inside 0..4095
wire signed [17:0] x_round = (x + 18'sd16) >>> 5;
wire signed [17:0] y_round = (y + 18'sd16) >>> 5;

wire [11:0] x_sat = (x_round < 0)    ? 12'd0    :
                    (x_round > 4095) ? 12'd4095 : x_round[11:0];
wire [11:0] y_sat = (y_round < 0)    ? 12'd0    :
                    (y_round > 4095) ? 12'd4095 : y_round[11:0];

always @(posedge clk) begin
   if (reset) begin
       x <= 18'sd79135;              // (1/Kh) * 65536
       y <= 18'sd0;
       z <= {2'b00, angle_in, 8'd0}; // angle * 256
       i <= 1;
       repeated <= 0;
       done <= 0;
       finished <= 0;
   end
   else begin
       done <= 0;                    // default: done is low
       if (i <= CYCLES) begin
          if (z >= 0) begin
             x <= x + (y >>> i);
             y <= y + (x >>> i);
             z <= z - atanh_value;
          end
          else begin
             x <= x - (y >>> i);
             y <= y - (x >>> i);
             z <= z + atanh_value;
          end
          if ((i == 4 || i == 13) && !repeated)
             repeated <= 1;          // keep the same i for one more clock
          else begin
             i <= i + 1;
             repeated <= 0;
          end
       end
       else if (!finished) begin
          cosh_out <= x_sat;
          sinh_out <= y_sat;
          done <= 1;                 // high for this one cycle only
          finished <= 1;
       end
   end
end

endmodule