// Contador con reset síncrono y habilitación (8 bits por defecto).
// Es el ejemplo mínimo para aprender cocotb (guía, capítulo 4) y síntesis (capítulo 6).
module contador #(
    parameter ANCHO = 8                // bits del contador
) (
    input  wire             clk,
    input  wire             rst,       // 1: pone la cuenta en 0
    input  wire             en,        // 1: cuenta; 0: se queda quieto
    output reg  [ANCHO-1:0] count
);
    always @(posedge clk) begin
        if (rst)
            count <= 0;
        else if (en)
            count <= count + 1'b1;
    end
endmodule
