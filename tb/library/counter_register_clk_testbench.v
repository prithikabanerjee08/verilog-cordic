`timescale 1ns/1ps

module counter_register_clk_testbench;

reg clk, reset;
reg [3:0] B;
wire [3:0] sum;
wire carry;
integer k, errors;

counter_register_clk counter_add(.clk(clk), .reset(reset), .B(B), .sum(sum), .carry(carry));

initial clk = 0;
always #5 clk = ~clk;

// {carry, sum} is the full 5-bit result, so it should equal count + B
task check(input integer count);
   begin
      if ({carry, sum} !== count + B) begin
         errors = errors + 1;
         $display("FAIL count=%0d B=%0d carry=%b sum=%0d", count, B, carry, sum);
      end
   end
endtask

initial begin
   $dumpfile("counter_clk_add.vcd");
   $dumpvars(0, counter_register_clk_testbench);
   errors = 0;
   B = 4'd5;
   reset = 1;
   @(negedge clk);              // one rising edge has passed with reset = 1
   check(0);
   reset = 0;

   for (k = 1; k <= 20; k = k + 1) begin   // goes past 15 to test the wrap
      @(negedge clk);
      check(k % 16);
   end

   reset = 1;                   // reset again in the middle of counting
   @(negedge clk);
   check(0);

   if (errors == 0) $display("PASS: reset, count 0-15 and wrap all correct");
   else             $display("FAIL: %0d errors", errors);
   $finish;
end

endmodule