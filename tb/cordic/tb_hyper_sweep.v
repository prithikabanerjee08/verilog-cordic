`timescale 1ns/1ps

// Runs all 256 inputs and writes "code sinh cosh in_range" to hyper_sweep.txt
// Also checks that done is one cycle wide and comes after 17 cycles
module tb_hyper_sweep;

reg clk, reset;
reg [7:0] angle_in;
wire [11:0] sinh_out, cosh_out;
wire done, in_range;
integer k, c, f, high_cycles, latency, errors;

cordic_cosh_sinh dut(.clk(clk), .reset(reset), .angle_in(angle_in),
                     .sinh_out(sinh_out), .cosh_out(cosh_out),
                     .done(done), .in_range(in_range));

initial clk = 0;
always #5 clk = ~clk;

initial begin
   $dumpfile("hyper.vcd");
   $dumpvars(0, tb_hyper_sweep);
   f = $fopen("hyper_sweep.txt", "w");
   errors = 0;
   for (k = 0; k < 256; k = k + 1) begin
      angle_in = k;
      reset = 1;
      @(negedge clk);
      reset = 0;
      high_cycles = 0;
      latency = 0;
      for (c = 1; c <= 25; c = c + 1) begin
         @(negedge clk);
         if (done === 1) begin
            high_cycles = high_cycles + 1;
            latency = c;
         end
      end
      if (high_cycles != 1 || latency != 17) errors = errors + 1;
      $fdisplay(f, "%0d %0d %0d %0d", k, sinh_out, cosh_out, in_range);
   end
   $fclose(f);
   if (errors == 0) $display("PASS: done is 1 cycle wide, latency 17 cycles");
   else             $display("FAIL: done is wrong for %0d inputs", errors);
   $finish;
end

endmodule