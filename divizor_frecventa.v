// Modul utilizat pentru divizarea frecvenței semnalului de ceas.
module divizor_frecventa #(
    parameter DIV_FACTOR = 1000
)(
    input  wire clk_i,         
    input  wire reset_n_i,     
    output reg  clk_div       
);

reg [23:0] counter;

always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i) begin
        counter <= 0;
        clk_div <= 1'b0;
    end else begin
        if (counter == DIV_FACTOR - 1) begin
            counter <= 0;
            clk_div <= 1'b1;   
        end else begin
            counter <= counter + 1;
            clk_div <= 1'b0;   
        end
    end
end

endmodule