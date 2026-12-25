`timescale 1ns/1ps

module lookup_table_testbench;

reg [3:0] index;
wire [3:0] prime;
integer k;

lookup_table dut(.index(index), .prime(prime));

initial begin
   for (k = 0; k < 16; k = k + 1) begin
      index = k;
      #10;
      $display("index=%0d prime=%0d", index, prime);
   end
   $finish;
end

endmodule