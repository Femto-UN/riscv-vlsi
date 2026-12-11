`timescale 1ns / 1ps

`define SIMULATION
module peripheral_div_TB;
   reg clk;
   reg  reset;
   reg  start;
   reg [15:0]d_in;
   reg cs;
   reg [4:0]addr;
   reg rd;
   reg wr;
   wire [31:0]d_out;

	peripheral_div uut (
		.clk(clk), 
		.reset(reset), 
		.d_in(d_in), 
		.cs(cs), 
		.addr(addr), 
		.rd(rd), 
		.wr(wr), 
		.d_out(d_out) 
	);

   parameter PERIOD = 20;
   // Initialize Inputs
   initial begin  
      clk = 0; reset = 0; d_in = 0; addr = 16'h0000; cs=0; rd=0; wr=0;
   end
   // clk generation
   initial         clk <= 0;
   always #(PERIOD/2) clk <= ~clk;

   initial begin 
    forever begin
     // Reset 
     @ (negedge clk);
	  reset = 1;
	  @ (negedge clk);
	  reset = 0;
     #(PERIOD*4)
     // A operator
	  cs=1; rd=0; wr=1;
	  d_in = 16'h00F0;     // A = 240
	  addr = 16'h0004;
     #(PERIOD)
     cs=0; rd=0; wr=0;
     #(PERIOD*3)
     // B operator
	  cs=1; rd=0; wr=1;
	  d_in = 16'h000F;
	  addr = 16'h0008;
     #(PERIOD)
     cs=0; rd=0; wr=0;
     #(PERIOD*3)
     // Init signal
	  cs=1; rd=0; wr=1;
	  d_in = 16'h0001;
	  addr = 16'h000C;
     #(PERIOD)
     cs=0; rd=0; wr=0;
     #(PERIOD)
     // read done: se pregunta hasta que done = 1, como haría el programa del procesador
     // (el divisor deja done en 1 solo unos ciclos y luego vuelve a START)
     cs=1; rd=1; wr=0;
     addr = 16'h0014;
     @(negedge clk);
     while (d_out[0] !== 1'b1) @(negedge clk);
     // read data (d_out es un registro: el dato aparece en el siguiente flanco)
     addr = 16'h0010;
     @(posedge clk); #1;
     // Revisión automática: debe dar 240 / 15 = 16
     if (d_out === 32'd16) $display("OK: el periférico leyó 240 / 15 = %0d", d_out);
     else                  $display("ERROR: el periférico leyó %0d, se esperaba 240 / 15 = 16", d_out);
     @(negedge clk);
     cs=0; rd=0; wr=0;
     #(PERIOD*20);   
    end
   end
	 

   initial begin: TEST_CASE
     $dumpfile("perip_div_TB.vcd");
     $dumpvars(-1, peripheral_div_TB);
     #(PERIOD*120) $finish;
   end

endmodule

