// Prueba de la máquina de estados del divisor (control_div.v).
// Recorre START -> SHIFT_DEC -> CHECK -> ADD -> ... -> END1 y muestra las
// salidas en consola; el VCD queda en simulation/control_TB.vcd (make simcontrol).
`timescale 1ns / 1ps
module control_TB;
  reg  clk = 0, rst = 1, init_in = 0, MSB = 0, z = 0;
  wire INIT, SH, DEC, LDA, DONE, DV0;

  control_div uut (.clk(clk), .rst(rst), .init_in(init_in), .MSB(MSB), .z(z),
                   .INIT(INIT), .SH(SH), .DEC(DEC), .LDA(LDA), .DONE(DONE), .DV0(DV0));

  always #5 clk = ~clk;   // reloj de 100 MHz

  initial begin
    $dumpfile("control_TB.vcd");
    $dumpvars(0, control_TB);
    $monitor("%4t ns  estado=%0d  INIT=%b SH=%b DEC=%b LDA=%b DV0=%b DONE=%b",
             $time, uut.state, INIT, SH, DEC, LDA, DV0, DONE);
    #20 rst = 0;
    #10 init_in = 1;           // orden de inicio
    #10 init_in = 0;
    #40 MSB = 1;               // resta negativa: no suma
    #40 MSB = 0;               // resta positiva: pasa por ADD
    #40 z = 1;                 // contador en cero: termina
    wait (DONE);
    #20 $display("OK: la FSM llegó a END1 (DONE = 1)");
    $finish;
  end

  initial #2000 begin $display("ERROR: la FSM no llegó a END1"); $finish; end
endmodule
