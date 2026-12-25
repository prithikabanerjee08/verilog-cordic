// Exhaustive testbench: runs cordic_sin_cos for all 256 input angles
// and writes "angle_code sin_out cos_out" to cordic_sweep.txt
`timescale 1ns/1ps
module tb_cordic_sweep;
  reg clk = 0, reset = 1;
  reg  [7:0]  angle_in;
  wire [11:0] sin_out, cos_out;
  wire done;
  integer k, f;

  cordic_sin_cos dut(.clk(clk), .reset(reset), .angle_in(angle_in),
                     .sin_out(sin_out), .cos_out(cos_out), .done(done));
  always #5 clk = ~clk;

  initial begin
    f = $fopen("cordic_sweep.txt", "w");
    for (k = 0; k < 256; k = k + 1) begin
      angle_in = k; reset = 1;
      @(posedge clk); @(posedge clk);
      reset = 0;
      wait (done); @(posedge clk);
      $fdisplay(f, "%0d %0d %0d", k, sin_out, cos_out);
    end
    $fclose(f);
    $display("Sweep done: 256 angles written to cordic_sweep.txt");
    $finish;
  end
endmodule
