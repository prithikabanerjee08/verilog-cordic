`timescale 1ns/1ps

// Checks chosen angles against exact values, printing the true angle in degrees
module cordic_sin_cos_testbench;

reg clk, reset;
reg [7:0] angle_in;
wire [11:0] sin_out, cos_out;
wire done;
integer errors;
real degrees, exact_sin, exact_cos;

cordic_sin_cos test(.clk(clk), .reset(reset), .angle_in(angle_in),
                    .sin_out(sin_out), .cos_out(cos_out), .done(done));

initial clk = 0;
always #5 clk = ~clk;

task check(input [7:0] code);
   begin
      angle_in = code;
      reset = 1;
      @(negedge clk);
      reset = 0;
      wait (done);
      @(negedge clk);
      degrees   = code * 90.0 / 256.0;
      exact_sin = 4096.0 * $sin(degrees * 3.14159265358979 / 180.0);
      exact_cos = 4096.0 * $cos(degrees * 3.14159265358979 / 180.0);
      $display("code=%3d angle=%5.2f deg | sin=%4d (exact %7.2f) | cos=%4d (exact %7.2f)",
               code, degrees, sin_out, exact_sin, cos_out, exact_cos);
      // allow 1 LSB, plus a tiny margin for real-number rounding
      if (sin_out - exact_sin > 1.001 || exact_sin - sin_out > 1.001 ||
          cos_out - exact_cos > 1.001 || exact_cos - cos_out > 1.001) begin
         errors = errors + 1;
         $display("FAIL: more than 1 LSB away");
      end
   end
endtask

initial begin
   $dumpfile("cos_sin.vcd");
   $dumpvars(0, cordic_sin_cos_testbench);
   errors = 0;
   check(8'd0);      // smallest input
   check(8'd1);      // smallest step
   check(8'd43);     // about 15 degrees
   check(8'd85);     // about 30 degrees
   check(8'd128);    // exactly 45 degrees
   check(8'd171);    // about 60 degrees
   check(8'd213);    // about 75 degrees
   check(8'd255);    // largest input, 89.65 degrees
   if (errors == 0) $display("PASS: all 8 angles within 1 LSB");
   else             $display("FAIL: %0d of 8 angles", errors);
   $finish;
end

endmodule