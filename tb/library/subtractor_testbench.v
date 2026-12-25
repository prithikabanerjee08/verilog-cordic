`timescale 1ns/1ps

module subtractor_testbench;

reg [3:0] a;
reg [3:0] b;
wire [3:0] d;
wire carry;

subtractor diff(.A(a), .B(b), .difference(d), .carry(carry));

initial begin
   a=4'b0001; b=4'b0001; #10;
   a=4'b0011; b=4'b0001; #10;
   a=4'b1100; b=4'b0111; #10;
   a=4'b0111; b=4'b1100; #10;
   $finish;
end

initial begin
   $monitor("A=%d   B=%d   Difference=%d" , a, b, d);
end

initial begin 
   $dumpfile("subtract.vcd");
   $dumpvars(0, subtractor_testbench);
end 

endmodule