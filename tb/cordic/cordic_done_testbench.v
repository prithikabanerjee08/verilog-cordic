`timescale 1ns/1ps

// Checks done for all 256 angles: one cycle wide, right latency, outputs held
module cordic_done_testbench;

reg clk, reset;
reg [7:0] angle_in;
wire [11:0] sin_out, cos_out;
wire done;
reg [11:0] sin_saved, cos_saved;
integer k, c, high_cycles, latency, errors;

cordic_sin_cos dut(.clk(clk), .reset(reset), .angle_in(angle_in),
                   .sin_out(sin_out), .cos_out(cos_out), .done(done));

initial clk = 0;
always #5 clk = ~clk;

initial begin
   $dumpfile("cordic_done.vcd");
   $dumpvars(0, cordic_done_testbench);
   errors = 0;
   for (k = 0; k < 256; k = k + 1) begin
      angle_in = k;
      reset = 1;
      @(negedge clk);
      reset = 0;
      high_cycles = 0;
      latency = 0;
      for (c = 1; c <= 40; c = c + 1) begin      // watch 40 clock cycles
         @(negedge clk);
         if (done === 1) begin
            high_cycles = high_cycles + 1;
            if (high_cycles == 1) begin
               latency = c;
               sin_saved = sin_out;
               cos_saved = cos_out;
            end
         end
      end
      if (high_cycles != 1 || latency != 15 ||
          sin_out !== sin_saved || cos_out !== cos_saved) begin
         errors = errors + 1;
         if (errors <= 5)
            $display("FAIL angle=%0d done high for %0d cycles, latency=%0d", k, high_cycles, latency);
      end
   end
   if (errors == 0) $display("PASS: done is 1 cycle wide, latency 15 cycles, outputs held");
   else             $display("FAIL: %0d of 256 angles", errors);
   $finish;
end

endmodule