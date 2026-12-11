// Contador de 8 bits con reset síncrono y habilitación.
// Es el ejemplo mínimo para aprender cocotb (guía, capítulo 4).
module contador (
    input  wire       clk,
    input  wire       rst,     // 1: pone la cuenta en 0
    input  wire       en,      // 1: cuenta; 0: se queda quieto
    output reg  [7:0] count
);
    always @(posedge clk) begin
        if (rst)
            count <= 8'd0;
        else if (en)
            count <= count + 8'd1;
    end
endmodule
