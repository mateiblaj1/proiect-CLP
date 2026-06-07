module modul_control(
    input clk_i,
    input reset_n_i,
    input service_i,

    input secventa_incheiata_n_i,
    input secventa_incheiata_s_i,
    input secventa_incheiata_e_i,
    input secventa_incheiata_v_i,

    output reg start_n_o,
    output reg start_s_o,
    output reg start_e_o,
    output reg start_v_o
);

reg [2:0] stare_curenta, stare_urmatoare;

localparam S_IDLE       = 3'd0;
localparam S_NORD       = 3'd1;
localparam S_SUD        = 3'd2;
localparam S_EST        = 3'd3;
localparam S_VEST       = 3'd4;
localparam S_MENTENANTA = 3'd5;

always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i)
        stare_curenta <= S_IDLE;
    else
        stare_curenta <= stare_urmatoare;
end

always @(*) begin
    if (service_i) begin
        stare_urmatoare = S_MENTENANTA;
    end else begin
        case (stare_curenta)
            S_IDLE: begin
                // Secventa incepe cu SUD
                stare_urmatoare = S_SUD; 
            end
            S_SUD: begin
                // Dupa SUD urmeaza EST
                if (secventa_incheiata_s_i) stare_urmatoare = S_EST; 
                else stare_urmatoare = S_SUD;
            end
            S_EST: begin
                // Dupa EST urmeaza VEST
                if (secventa_incheiata_e_i) stare_urmatoare = S_VEST;
                else stare_urmatoare = S_EST;
            end
            S_VEST: begin
                // Dupa VEST urmeaza NORD
                if (secventa_incheiata_v_i) stare_urmatoare = S_NORD;
                else stare_urmatoare = S_VEST;
            end
            S_NORD: begin
                // NORD este ultima din ciclu, se intoarce in IDLE
                if (secventa_incheiata_n_i) stare_urmatoare = S_IDLE;
                else stare_urmatoare = S_NORD;
            end
            S_MENTENANTA: begin
                if (!service_i) stare_urmatoare = S_IDLE;
                else stare_urmatoare = S_MENTENANTA;
            end
            default: stare_urmatoare = S_IDLE;
        endcase
    end
end

always @(posedge clk_i or negedge reset_n_i) begin
    if (!reset_n_i) begin
        start_n_o <= 1'b0;
        start_s_o <= 1'b0;
        start_e_o <= 1'b0;
        start_v_o <= 1'b0;
    end else begin
        // Start pentru SUD (prima din secventa sau dupa NORD)
        start_s_o <= (stare_curenta == S_IDLE && stare_urmatoare == S_SUD) || 
                     (stare_curenta == S_NORD && secventa_incheiata_n_i);
        // Start pentru EST
        start_e_o <= (stare_curenta == S_SUD && secventa_incheiata_s_i);
        // Start pentru VEST
        start_v_o <= (stare_curenta == S_EST && secventa_incheiata_e_i);
        // Start pentru NORD
        start_n_o <= (stare_curenta == S_VEST && secventa_incheiata_v_i);
    end
end

endmodule