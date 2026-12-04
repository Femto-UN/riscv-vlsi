// LED blink para la Tang Primer 20K Dock (reloj de 27 MHz en H11)
// Los 6 LEDs del Dock muestran un contador binario; los LEDs encienden en bajo.
module blink (
    input  wire       clk,
    output wire [5:0] led
);
    reg [28:0] cnt = 0;

    always @(posedge clk)
        cnt <= cnt + 1'b1;

    // cnt[23] cambia cada ~0,31 s -> led[0] parpadea a ~1,6 Hz
    assign led = ~cnt[28:23];
endmodule
