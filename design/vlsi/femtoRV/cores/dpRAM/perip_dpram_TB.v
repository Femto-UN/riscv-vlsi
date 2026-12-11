// Prueba del periférico de memoria de doble puerto (perip_dpram.v + dpram.v).
// Escribe tres palabras por el puerto A y lee por el puerto B la última
// escrita (el puerto B lee en la dirección contador - 1). make iversim
`timescale 1ns / 1ps
module perip_dpram_TB;
  reg         clk = 0, reset = 1, cs = 0, rd = 0, wr = 0;
  reg  [15:0] addr = 0, d_in = 0;
  wire [15:0] d_out;

  peripheral_dpram uut (.clk(clk), .reset(reset), .d_in(d_in), .cs(cs),
                        .addr(addr), .rd(rd), .wr(wr), .d_out(d_out));

  always #5 clk = ~clk;   // reloj de 100 MHz

  task escribir(input [15:0] a, input [15:0] d);
    begin
      @(negedge clk) begin addr = a; d_in = d; cs = 1; wr = 1; end
      @(negedge clk) begin cs = 0; wr = 0; end
    end
  endtask

  initial begin
    $dumpfile("perip_dpram_TB.vcd");
    $dumpvars(0, perip_dpram_TB);
    #20 reset = 0;
    escribir(0, 16'h1111);
    escribir(1, 16'h2222);
    escribir(2, 16'h3333);
    @(negedge clk) begin cs = 1; rd = 1; end   // puerto B: dirección contador - 1 = 2
    @(negedge clk) begin cs = 0; rd = 0; end
    if (d_out === 16'h3333) $display("OK: el puerto B leyó %h", d_out);
    else                    $display("ERROR: se esperaba 3333 y se leyó %h", d_out);
    #20 $finish;
  end
endmodule
