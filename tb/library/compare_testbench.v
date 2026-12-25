`timescale 1ns/1ps

module compare_testbench;

reg [3:0] a, b;
wire [3:0] d;
wire carry, gt_unsigned, gt_signed;
integer i, j, err_sub, err_u, err_s;

subtractor          s1(.A(a), .B(b), .difference(d), .carry(carry));
comparator_unsigned c1(.A(a), .B(b), .greater(gt_unsigned));
comparator_signed   c2(.A(a), .B(b), .greater(gt_signed));

initial begin
   $dumpfile("compare.vcd");
   $dumpvars(0, compare_testbench);
   err_sub = 0; err_u = 0; err_s = 0;
   for (i = 0; i < 16; i = i + 1)
      for (j = 0; j < 16; j = j + 1) begin
         a = i; b = j;
         #10;
         if (d !== ((i - j) & 15) || carry !== (i >= j)) begin
            err_sub = err_sub + 1;
            $display("FAIL subtract A=%0d B=%0d diff=%0d carry=%b", a, b, d, carry);
         end
         if (gt_unsigned !== (a > b)) begin
            err_u = err_u + 1;
            $display("FAIL unsigned A=%0d B=%0d greater=%b", a, b, gt_unsigned);
         end
         if (gt_signed !== ($signed(a) > $signed(b))) begin
            err_s = err_s + 1;
            $display("FAIL signed A=%0d B=%0d greater=%b", $signed(a), $signed(b), gt_signed);
         end
      end
   $display("Subtractor errors          : %0d of 256", err_sub);
   $display("Unsigned comparator errors : %0d of 256", err_u);
   $display("Signed comparator errors   : %0d of 256", err_s);
   $finish;
end

endmodule