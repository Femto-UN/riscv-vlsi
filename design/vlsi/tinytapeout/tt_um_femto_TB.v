`timescale 1ns / 1ps
module tt_um_femto_TB();
// Testbench uses a 10 MHz clock
// Want to interface to 115200 baud UART
// 25000000 / 115200 = 217 Clocks Per Bit.
parameter tck              = 40;
parameter c_BIT_PERIOD     = 8680;
wire VPWR = 1'b1;
wire VGND = 1'b0;

  reg  CLK;
  reg  i;
  reg  RESET; 
  wire LEDS;
  reg  RXD = 1'b0;
  reg  interrupt_request = 1'b0;

  wire TXD;
  wire spi_cs;
  wire spi_clk;
  wire spi_miso;
  wire spi_mosi;
  wire spi_cs_n_ram;
  wire spi_miso_flash;
  wire spi_miso_ram;
  wire libre1, libre4;  // uo_out[1] y uo_out[4] no se usan con el bus único
  wire spi_clk_ram, spi_mosi_ram;  // bus de la RAM (en el bus único son SCK y MOSI)
  wire ena = 1'b1;      // diseño habilitado, como en el chip real
  wire reset_n = 1'b1;  // VDD siempre alimentado


tt_um_femto uut(
    .clk    (CLK),
    .ena    (ena),
    .rst_n  (RESET),
`ifdef USE_POWER_PINS
    .VPWR   (VPWR),
    .VGND   (VGND),
`endif
`ifdef USE_POWER_PINS
    // make tt_um_femto: tt_um_femto.v es la netlist del chip fabricado, que
    // tiene dos buses SPI (uno para la flash y otro para la RAM).
    .ui_in  ({4'b0000, interrupt_request, RXD, spi_miso_ram, spi_miso_flash}),
    .uo_out ({TXD, LEDS, spi_clk, spi_clk_ram, spi_cs_n_ram, spi_cs, spi_mosi_ram, spi_mosi}));
`else
    .ui_in  ({4'b0000, interrupt_request, RXD, 1'b0, spi_miso}),
    .uo_out ({TXD, LEDS, spi_clk, libre4, spi_cs_n_ram, spi_cs, libre1, spi_mosi}));

  // Bus SPI único: la flash y la RAM comparten MOSI, SCK y MISO.
  // El modelo de la RAM no suelta SO, así que MISO se toma de la memoria seleccionada.
  assign spi_miso = (spi_cs_n_ram == 1'b0) ? spi_miso_ram : spi_miso_flash;
  assign spi_clk_ram  = spi_clk;
  assign spi_mosi_ram = spi_mosi;
`endif


  // Takes in input byte and serializes it 
  task UART_WRITE_BYTE;
    input [7:0] i_Data;
    integer     ii;
    begin

      // Send Start Bit
      RXD <= 1'b0;
      #(c_BIT_PERIOD);
      #1000;
      // Send Data Byte
      for (ii=0; ii<8; ii=ii+1)
        begin
          RXD <= i_Data[ii];
          #(c_BIT_PERIOD);
        end

      // Send Stop Bit
      RXD <= 1'b1;
      #(c_BIT_PERIOD);
     end
  endtask // UART_WRITE_BYTE

 spiflash flash0(
	.csb(spi_cs),
	.clk(spi_clk),
	.io0(spi_mosi), // MOSI
	.io1(spi_miso_flash) // MISO
);


  FRAM_SPI flashram0(
   .CSB(spi_cs_n_ram),     // Chip Select (activo en bajo)
   .SCK(spi_clk_ram),    // SPI Clock
   .SI(spi_mosi_ram),     // Serial Input (MOSI)
   .SO(spi_miso_ram),     // Serial Output (MISO)
   .VDD(reset_n),
   .WPB(1'b1)
  );




initial         CLK <= 0;
always #(tck/2) CLK <= ~CLK;

  // Fin de la simulación: respuesta del programa + MARGEN, o corte en MAX_CICLOS
  reg fin_estimulos = 0;
  // Cada bit de la UART dura 208 ciclos de reloj (divisor de 13 x 16), en el RTL y en las netlists.
  // Objetivo: firmware_flash.hex envía "Hello World " (12 bytes) leído de la RAM.
  // Medido en RTL: termina en ~102 000 ciclos (objetivo + MARGEN); MAX_CICLOS = 1.2 x eso.
  // Con -DBENCH el propio femto.v ya imprime lo que se envía, así que tb_limite no lo repite.
`ifdef BENCH
  localparam MOSTRAR_UART = 0;
`else
  localparam MOSTRAR_UART = 1;
`endif
  localparam CICLOS_BIT = 208;
  tb_limite #(.MAX_CICLOS(125000), .MARGEN(50000), .CICLOS_POR_BIT(CICLOS_BIT), .MOSTRAR(MOSTRAR_UART),
              .BYTES_OBJETIVO(12))
    limite (.clk(CLK), .txd(TXD), .fin_estimulos(fin_estimulos));


   reg[4:0] prev_LEDS = 0;
   initial begin
	 if(LEDS != prev_LEDS) begin
	    $display("LEDS = %b",LEDS);
	 end
	 prev_LEDS <= LEDS;
	
   end
   
   
       reg [8*512-1:0] archivo_vcd;   // ruta del VCD: +vcd=<archivo> (la pone el Makefile)
       integer idx; 
   initial begin

    if (!$value$plusargs("vcd=%s", archivo_vcd)) archivo_vcd = "tt_um_femto_TB.vcd";
    $dumpfile(archivo_vcd);
    $dumpvars(1, tt_um_femto_TB);   // pines del chip vistos desde el testbench
`ifdef SIM
    $dumpvars(0, uut);              // RTL: todas las señales internas
`else
    $dumpvars(0, uut.clk, uut.rst_n, uut.ui_in, uut.uo_out);   // netlists: solo los pines (adentro hay miles de compuertas)
`endif
    $dumpvars(1, flash0);
    $dumpvars(1, flashram0);
`ifdef SIM   // solo RTL: en las netlists el banco de registros ya no existe con ese nombre
    for(idx = 0; idx < 32; idx = idx +1)  $dumpvars(0, tt_um_femto_TB.uut.femto0.CPU.registerFile[idx]);
`endif
    for(idx = 0; idx < 64; idx = idx +1)  $dumpvars(0, tt_um_femto_TB.flashram0.mem[idx]);

    #0   RXD   = 1;
    #0   RESET = 0;
    #80  RESET = 0;
  #160 RESET = 1;


    for (idx=0; idx<20; idx=idx+1) begin
      @(posedge CLK);
      interrupt_request = 1;
      @(posedge CLK);
      interrupt_request = 0;
      repeat (400)  @(posedge CLK);
    end 
    #(tck*100000)
    UART_WRITE_BYTE(8'h38);
    #(tck*8000)

    UART_WRITE_BYTE(8'h2A);    // Operator *
    #(tck*8000)   

    UART_WRITE_BYTE(8'h39);
    #(tck*120000)

    UART_WRITE_BYTE(8'h38);
    #(tck*8000)

    UART_WRITE_BYTE(8'h2A);    // Operator *
    #(tck*8000)   

    UART_WRITE_BYTE(8'h37);
    #(tck*8000)

//    @(posedge CLK);
    fin_estimulos = 1;   // tb_limite termina la simulación
 end


endmodule

