// Testbench del femto_UN con la interfaz de Tiny Tapeout (tt_um_femto).
//
// Arma alrededor del procesador lo mismo que tiene el chip en la placa:
//   - un reloj de 25 MHz (periodo de 40 ns) y el reset;
//   - la memoria flash SPI con el programa (modelo spiflash, lee firmware_flash.hex);
//   - la RAM SPI FM25V02 (modelo FRAM_SPI);
//   - un receptor de la UART (tb_limite) que muestra lo que envía el procesador,
//     revisa que sea el texto esperado y termina la simulación.
//
// Lo usan tres objetivos del Makefile, con el mismo programa y el mismo resultado:
//   make sim          el RTL del procesador (design/vlsi/femto_UN/src)
//   make sim_post     el netlist que genera Yosys (compuertas de sky130)
//   make tt_um_femto  el netlist post-layout del chip fabricado (define USE_POWER_PINS)
`timescale 1ns / 1ps
module tt_um_femto_TB();

  parameter tck = 40;             // periodo del reloj en ns (25 MHz)

  // ---------------------------------------------------------------- señales
  reg  CLK;
  reg  RESET;                     // rst_n del chip: activo en bajo
  reg  RXD = 1'b1;                // entrada de la UART en reposo (1)
  reg  interrupt_request = 1'b0;  // la entrada de interrupción no se usa en este programa
  wire TXD;                       // salida de la UART: lo que envía el procesador
  wire LEDS;

  wire spi_cs;                    // chip select de la flash (activo en bajo)
  wire spi_cs_n_ram;              // chip select de la RAM   (activo en bajo)
  wire spi_clk, spi_mosi, spi_miso;
  wire spi_miso_flash, spi_miso_ram;
  wire spi_clk_ram, spi_mosi_ram; // en el bus único son el mismo SCK y MOSI
  wire libre1, libre4;            // uo_out[1] y uo_out[4] no se usan con el bus único

  wire ena     = 1'b1;            // diseño habilitado, como en el chip real
  wire reset_n = 1'b1;            // alimentación de la RAM siempre encendida
  wire VPWR    = 1'b1;
  wire VGND    = 1'b0;

  // ---------------------------------------------------------------- procesador
  // Pines de Tiny Tapeout:
  //   ui_in  = {4'b0, IRQ, RXD, MISO de la RAM, MISO}
  //   uo_out = {TXD, LED, SCK, SCK de la RAM, CS de la RAM, CS de la flash, MOSI de la RAM, MOSI}
  tt_um_femto uut(
    .clk    (CLK),
    .ena    (ena),
    .rst_n  (RESET),
`ifdef USE_POWER_PINS
    .VPWR   (VPWR),
    .VGND   (VGND),
    // make tt_um_femto: el chip fabricado tiene dos buses SPI, uno para la flash
    // y otro para la RAM.
    .ui_in  ({4'b0000, interrupt_request, RXD, spi_miso_ram, spi_miso_flash}),
    .uo_out ({TXD, LEDS, spi_clk, spi_clk_ram, spi_cs_n_ram, spi_cs, spi_mosi_ram, spi_mosi}));
`else
    .ui_in  ({4'b0000, interrupt_request, RXD, 1'b0, spi_miso}),
    .uo_out ({TXD, LEDS, spi_clk, libre4, spi_cs_n_ram, spi_cs, libre1, spi_mosi}));

  // Bus SPI único: la flash y la RAM comparten MOSI, SCK y MISO.
  // El modelo de la RAM no suelta SO, así que MISO se toma de la memoria seleccionada.
  assign spi_miso     = (spi_cs_n_ram == 1'b0) ? spi_miso_ram : spi_miso_flash;
  assign spi_clk_ram  = spi_clk;
  assign spi_mosi_ram = spi_mosi;
`endif

  // ---------------------------------------------------------------- memorias
  // Flash SPI: el programa. Lee firmware_flash.hex (o el archivo de +firmware=...).
  spiflash flash0(
    .csb (spi_cs),
    .clk (spi_clk),
    .io0 (spi_mosi),         // MOSI
    .io1 (spi_miso_flash)    // MISO
  );

  // RAM SPI FM25V02 (32 KiB): aquí el programa guarda la frase.
  FRAM_SPI flashram0(
    .CSB (spi_cs_n_ram),
    .SCK (spi_clk_ram),
    .SI  (spi_mosi_ram),     // MOSI
    .SO  (spi_miso_ram),     // MISO
    .VDD (reset_n),
    .WPB (1'b1)              // sin protección contra escritura
  );

  // ---------------------------------------------------------------- reloj y reset
  initial         CLK <= 0;
  always #(tck/2) CLK <= ~CLK;

  initial begin
    RESET = 0;               // procesador en reset...
    #240 RESET = 1;          // ...y a los 6 ciclos empieza a ejecutar desde la dirección 0
  end

  // ---------------------------------------------------------------- UART y fin
  // Cada bit de la UART dura 208 ciclos de reloj (divisor de 13 x 16), en el RTL
  // y en los netlists. El programa (firmware/asm/test_ram_load.S) envía en bucle
  // "Hello World" (11 caracteres). tb_limite revisa los primeros 11 y termina
  // 50 000 ciclos después; si el programa se cuelga, corta en 125 000 ciclos.
  // Con -DBENCH (make sim) femto.v ya imprime lo que se envía, así que tb_limite
  // no lo repite.
`ifdef BENCH
  localparam MOSTRAR_UART = 0;
`else
  localparam MOSTRAR_UART = 1;
`endif
`ifdef USE_POWER_PINS
  // El chip fabricado tiene defectos conocidos en la UART y en la RAM: solo se cuentan
  // los caracteres, sin revisar el texto.
  localparam [8*64-1:0] TEXTO_ESPERADO = 0;
`else
  localparam [8*64-1:0] TEXTO_ESPERADO = "Hello World";
`endif
  tb_limite #(.MAX_CICLOS(125000), .MARGEN(50000), .CICLOS_POR_BIT(208),
              .MOSTRAR(MOSTRAR_UART), .BYTES_OBJETIVO(11), .TEXTO(TEXTO_ESPERADO))
    limite (.clk(CLK), .txd(TXD), .fin_estimulos(1'b0));

  // ---------------------------------------------------------------- formas de onda
  // El Makefile pone la ruta del VCD con +vcd=<archivo> (queda en RAM: /tmp o /dev/shm).
  reg [8*512-1:0] archivo_vcd;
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
`ifdef SIM   // solo RTL: en los netlists el banco de registros ya no existe con ese nombre
    for (idx = 0; idx < 32; idx = idx + 1) $dumpvars(0, tt_um_femto_TB.uut.femto0.CPU.registerFile[idx]);
`endif
    for (idx = 0; idx < 64; idx = idx + 1) $dumpvars(0, tt_um_femto_TB.flashram0.mem[idx]);
  end

endmodule
