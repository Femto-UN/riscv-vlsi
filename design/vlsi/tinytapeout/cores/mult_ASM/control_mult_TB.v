// Prueba de la máquina de estados del multiplicador (control_mult.v).
// Recorre START -> CHECK -> ADD/SHIFT -> ... -> END y muestra las salidas
// en consola; el VCD queda en simulation/control_TB.vcd (make simcontrol).
`timescale 1ns / 1ps
module control_TB;
  reg  clk = 0, rst = 1, init = 0, lsb_B = 0, z = 0;
  wire done, sh, reset, add;

  control_mult uut (.clk(clk), .rst(rst), .lsb_B(lsb_B), .init(init), .z(z),
                    .done(done), .sh(sh), .reset(reset), .add(add));

  always #5 clk = ~clk;   // reloj de 100 MHz

  initial begin
    $dumpfile("control_TB.vcd");
    $dumpvars(0, control_TB);
    $monitor("%4t ns  estado=%0d  reset=%b add=%b sh=%b done=%b",
             $time, uut.state, reset, add, sh, done);
    #20 rst = 0;
    #10 init = 1; lsb_B = 1;   // bit menos significativo en 1: pasa por ADD
    #10 init = 0;
    #40 lsb_B = 0;             // bit en 0: solo desplaza
    #40 z = 1;                 // ya no quedan bits: termina
    wait (done);
    #20 $display("OK: la FSM llegó a END (done = 1)");
    $finish;
  end

  initial #2000 begin $display("ERROR: la FSM no llegó a END"); $finish; end
endmodule
