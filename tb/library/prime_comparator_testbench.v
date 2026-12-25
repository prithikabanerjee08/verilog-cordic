`timescale 1ns/1ps

module prime_comparator_testbench;

reg clk, reset;
reg [3:0] user_input;
wire [3:0] index, prime;
wire greater;
reg [3:0] expected [0:5];
integer n, k, errors, checks;

prime_comparator check(.clk(clk), .reset(reset), .user_input(user_input),
                       .index(index), .prime(prime), .greater(greater));

initial clk = 0;
always #5 clk = ~clk;

initial begin
   $dumpfile("prime_compare.vcd");
   $dumpvars(0, prime_comparator_testbench);
   expected[0] = 2;  expected[1] = 3;  expected[2] = 5;
   expected[3] = 7;  expected[4] = 11; expected[5] = 13;
   errors = 0; checks = 0;

   user_input = 0;
   reset = 1;
   @(negedge clk);
   reset = 0;

   for (n = 0; n < 16; n = n + 1) begin       // every possible input
      user_input = n;
      for (k = 0; k < 6; k = k + 1) begin     // one full trip through the table
         #1;                                  // let the logic settle
         checks = checks + 1;
         if (index !== k || prime !== expected[k] || greater !== (expected[k] > n)) begin
            errors = errors + 1;
            $display("FAIL input=%0d index=%0d prime=%0d greater=%b", n, index, prime, greater);
         end
         if (n == 5)
            $display("input=%0d index=%0d prime=%0d greater=%b", n, index, prime, greater);
         @(negedge clk);
      end
   end

   if (errors == 0) $display("PASS: all %0d checks correct", checks);
   else             $display("FAIL: %0d of %0d checks wrong", errors, checks);
   $finish;
end

endmodule