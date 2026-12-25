`timescale 1ns/1ps

module twos_complement_testbench;

reg [3:0] x;
wire [3:0] x_comp;
reg [3:0] expected;
integer k, errors;

twos_complement dut(.X(x), .X_comp(x_comp), .carry());

initial begin
   $dumpfile("twos_complement.vcd");
   $dumpvars(0, twos_complement_testbench);
   errors = 0;
   for (k = 0; k < 16; k = k + 1) begin
      x = k;
      expected = 16 - k;      // reference value, worked out independently
      #10;
      if (x_comp !== expected) begin
         errors = errors + 1;
         $display("FAIL X=%b got=%b expected=%b", x, x_comp, expected);
      end
   end
   if (errors == 0) $display("PASS: all 16 inputs correct");
   else             $display("FAIL: %0d of 16 inputs wrong", errors);
   $finish;
end

endmodule