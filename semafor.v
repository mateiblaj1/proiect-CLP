module semafor #(
    parameter SEC_V    = 15,
    parameter SEC_V_P  = 8,
    parameter SEC_V_PI = 7
)(
    input clk_i,
    input reset_n_i,
    input clk_div,         
    input service_i,
    input start_i_auto,
    input start_i_pietoni, 

    output verde_auto_o,
    output galben_auto_o,
    output rosu_auto_o,
    
    output wire pietoni_o, // Singura linie pentru pietoni (1 = Verde, 0 = Roșu, Toggle = Intermitent)
    output reg secventa_incheiata_o
);

reg [2:0] stare_curenta;
reg [5:0] counter_secunde;
reg cerere_pietoni;
reg toggle_intermitent; 

localparam S_ROSU       = 3'd0;
localparam S_VERDE      = 3'd1;
localparam S_GALBEN     = 3'd2;
localparam S_V_PIETONI  = 3'd3;
localparam S_TERMINAT   = 3'd4;
localparam S_MENTENANTA = 3'd5;

// Memorare apăsare buton pieton
always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i) begin
        cerere_pietoni <= 1'b0;
    end else begin
        if (start_i_pietoni) begin
            cerere_pietoni <= 1'b1;
        end else if (stare_curenta == S_TERMINAT) begin
            cerere_pietoni <= 1'b0;
        end
    end
end

// Generator pentru starea intermitentă (clipește la fiecare secundă/puls clk_div)
always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i) begin
        toggle_intermitent <= 1'b0;
    end else if (clk_div) begin
        toggle_intermitent <= ~toggle_intermitent;
    end
end

// Mașina de stări
always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i) begin
        stare_curenta        <= S_ROSU;
        counter_secunde      <= 0;
        secventa_incheiata_o <= 0;
    end else begin
        if (service_i) begin
            stare_curenta <= S_MENTENANTA;
        end else begin
            case (stare_curenta)
                S_ROSU: begin
                    secventa_incheiata_o <= 0;
                    counter_secunde      <= 0;
                    if (start_i_auto) begin
                        stare_curenta <= S_VERDE;
                    end
                end

                S_VERDE: begin
                    if (clk_div) begin 
                        if (counter_secunde < SEC_V - 1) begin
                            counter_secunde <= counter_secunde + 1;
                        end else begin
                            counter_secunde <= 0;
                            stare_curenta   <= S_GALBEN;
                        end
                    end
                end

                S_GALBEN: begin
                    if (clk_div) begin
                        if (counter_secunde < 2 - 1) begin // Configurat pentru 2 secunde de galben conform proiectului
                            counter_secunde <= counter_secunde + 1;
                        end else begin
                            counter_secunde <= 0;
                            if (cerere_pietoni) begin
                                stare_curenta <= S_V_PIETONI;
                            end else begin
                                stare_curenta <= S_TERMINAT;
                            end
                        end
                    end
                end

                S_V_PIETONI: begin
                    if (clk_div) begin
                        if (counter_secunde < (SEC_V_P + SEC_V_PI) - 1) begin
                            counter_secunde <= counter_secunde + 1;
                        end else begin
                            counter_secunde <= 0;
                            stare_curenta   <= S_TERMINAT;
                        end
                    end
                end

                S_TERMINAT: begin
                    secventa_incheiata_o <= 1;
                    stare_curenta        <= S_ROSU;
                end

                S_MENTENANTA: begin
                    counter_secunde <= 0;
                    if (!service_i) begin
                        stare_curenta <= S_ROSU;
                    end
                end

                default: stare_curenta <= S_ROSU;
            endcase
        end
    end
end

assign verde_auto_o  = (stare_curenta == S_VERDE);
assign galben_auto_o = (stare_curenta == S_GALBEN) || (stare_curenta == S_MENTENANTA && toggle_intermitent);
assign rosu_auto_o   = (stare_curenta != S_VERDE) && (stare_curenta != S_GALBEN);


assign pietoni_o = (stare_curenta == S_MENTENANTA) ? toggle_intermitent : (stare_curenta == S_V_PIETONI)   ? ((counter_secunde < SEC_V_P) ? 1'b1 : toggle_intermitent) : 1'b0;

endmodule