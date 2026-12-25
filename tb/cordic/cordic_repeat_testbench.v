`timescale 1ns/1ps

// Prints the iteration number used on each clock, to see the repeat
module cordic_repeat_testbench;

reg clk, reset;
wire [11:0] sinh_out, cosh_out;
wire done;

cordic_cosh_sinh uut(.clk(clk), .reset(reset), .angle_in(8'd80),
                     .sinh_out(sinh_out), .cosh_out(cosh_out), .done(done));

initial clk = 0;
always #5 clk = ~clk;

initial begin
   reset = 1;
   @(negedge clk);
   reset = 0;
   $write("Iterations used:");
   while (uut.i <= uut.CYCLES) begin
      $write(" %0d", uut.i);
      @(negedge clk);
   end
   $display("");
   $finish;
end

endmodule