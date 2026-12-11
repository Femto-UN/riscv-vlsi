// Límite de tiempo para las simulaciones del femto_UN (RTL y post-síntesis).
//
// - Muestra en consola lo que el procesador envía por la UART (TXD).
// - Termina la simulación (OK) cuando se cumple el objetivo, más MARGEN ciclos:
//     * si BYTES_OBJETIVO > 0: cuando la UART ya envió esa cantidad de bytes;
//     * si no: cuando el testbench pone fin_estimulos = 1 y la UART lleva
//       MARGEN ciclos sin transmitir.
//   Así corre solo lo necesario para que el programa cumpla, más un margen.
// - Si se llega a MAX_CICLOS la simulación se corta (se quedó colgada), así
//   nunca corre indefinidamente ni llena el disco con el VCD.
`timescale 1ns / 1ps
module tb_limite #(
    parameter MAX_CICLOS     = 1000000,
    parameter MARGEN         = 50000,
    parameter CICLOS_POR_BIT = 217,     // ciclos de reloj por bit de la UART
    parameter MOSTRAR        = 1,       // 1: imprime lo que llega por TXD
    parameter BYTES_OBJETIVO = 0        // bytes esperados por la UART (0: no se usa)
) (
    input clk,
    input txd,
    input fin_estimulos
);
    integer   ciclos   = 0;   // ciclos desde el inicio
    integer   silencio = 0;   // ciclos seguidos sin actividad en TXD
    integer   cuenta   = 0;   // ciclos hasta la siguiente muestra
    integer   bit_n    = 0;
    reg       recibiendo = 0;
    reg [7:0] dato;
    integer   bytes    = 0;   // caracteres recibidos por la UART
    integer   tras_obj = 0;   // ciclos desde que se cumplió BYTES_OBJETIVO

    always @(posedge clk) begin
        ciclos <= ciclos + 1;

        // Receptor UART: muestrea cada bit en su mitad
        if (!recibiendo) begin
            if (txd == 1'b0) begin                     // bit de inicio
                recibiendo <= 1;
                bit_n      <= 0;
                cuenta     <= CICLOS_POR_BIT + CICLOS_POR_BIT / 2;
            end
        end else if (cuenta > 1) begin
            cuenta <= cuenta - 1;
        end else if (bit_n < 8) begin                  // bits de datos
            dato[bit_n] <= txd;
            bit_n       <= bit_n + 1;
            cuenta      <= CICLOS_POR_BIT;
        end else begin                                 // bit de parada
            if (MOSTRAR) begin
                $write("%c", dato);
                $fflush;
            end
            bytes <= bytes + 1;
            recibiendo <= 0;
        end

        // Silencio en la UART (solo cuenta si TXD está en 1; X o Z no es silencio)
        if (recibiendo || txd !== 1'b1) silencio <= 0;
        else                           silencio <= silencio + 1;

        // Objetivo por cantidad de bytes
        if (BYTES_OBJETIVO > 0 && bytes >= BYTES_OBJETIVO) tras_obj <= tras_obj + 1;

        // Fin de la simulación
        if ((BYTES_OBJETIVO > 0) ? (tras_obj >= MARGEN)
                                 : (fin_estimulos && silencio >= MARGEN)) begin
            if (bytes == 0)
                $display("\n[tb_limite] AVISO: la UART no envió nada (%0d ciclos)", ciclos);
            else
                $display("\n[tb_limite] OK: %0d caracteres, terminó en %0d ciclos", bytes, ciclos);
            $finish;
        end
        if (ciclos >= MAX_CICLOS) begin
            $display("\n[tb_limite] TIMEOUT: se cortó en MAX_CICLOS = %0d", MAX_CICLOS);
            $finish;
        end
    end
endmodule
