`timescale 1ns/1ps

module adder_4bit_testbench;

reg [3:0] a;
reg [3:0] b;
wire [3:0] sum;
wire carry;

adder_4bit add(.A(a), .B(b), .S(sum), .C(carry));

initial begin
   a=4'b0000; b=4'b0000;
   #10;

   a=4'b0010; b=4'b0001;
   #10;

   a=4'b1100; b=4'b0011;
   #10;

   a=4'b0110; b=4'b0011;
   #10;

   a=4'b1111; b=4'b0011;
   #10;

   a=4'b1111; b=4'b1111;
   #10;
$finish;
end

initial begin
   $monitor("A=%d   B=%d   Sum=%d    Carry=%d", a, b, sum, carry);
end

initial begin 
   $dumpfile("add.vcd");
   $dumpvars(0, adder_4bit_testbench);
end 

endmodule