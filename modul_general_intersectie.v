module modul_general_intersectie(
    input clk_i,
    input reset_n_i,
    input service_i,

    input pietoni_bt_i_n,
    input pietoni_bt_i_s,
    input pietoni_bt_i_e,
    input pietoni_bt_i_v,

    output verde_auto_nord, galben_auto_nord, rosu_auto_nord,
    output pietoni_nord, // Port unic

    output wire verde_auto_sud, galben_auto_sud, rosu_auto_sud,
    output wire pietoni_sud, // Port unic

    output wire verde_auto_est, galben_auto_est, rosu_auto_est,
    output wire pietoni_est, // Port unic

    output wire verde_auto_vest, galben_auto_vest, rosu_auto_vest,
    output wire pietoni_vest // Port unic
);

wire clk_div;
wire start_n_o, start_s_o, start_e_o, start_v_o;
wire secventa_incheiata_n, secventa_incheiata_s, secventa_incheiata_e, secventa_incheiata_v;

// Instanțiere Divizor Frecvență
divizor_frecventa #(.DIV_FACTOR(10)) divizor (
    .clk_i(clk_i), .reset_n_i(reset_n_i), .clk_div(clk_div)
);

// Instanțiere Modul Control
modul_control control (
    .clk_i(clk_i), 
    .reset_n_i(reset_n_i), 
    .service_i(service_i),
    .secventa_incheiata_n_i(secventa_incheiata_n), 
    .secventa_incheiata_s_i(secventa_incheiata_s),
    .secventa_incheiata_e_i(secventa_incheiata_e), 
    .secventa_incheiata_v_i(secventa_incheiata_v),
    .start_n_o(start_n_o), 
    .start_s_o(start_s_o), 
    .start_e_o(start_e_o), 
    .start_v_o(start_v_o)
);

// NORD (Verde: 20s, Pietoni V: 13s, Pietoni V_Int: 6s)
semafor #(.SEC_V(20), .SEC_V_P(13), .SEC_V_PI(6)) semafor_nord (
    .clk_i(clk_i), 
    .reset_n_i(reset_n_i), 
    .clk_div(clk_div), 
    .service_i(service_i),
    .start_i_auto(start_n_o), 
    .start_i_pietoni(pietoni_bt_i_n),
    .verde_auto_o(verde_auto_nord), 
    .galben_auto_o(galben_auto_nord), 
    .rosu_auto_o(rosu_auto_nord),
    .pietoni_o(pietoni_nord), 
    .secventa_incheiata_o(secventa_incheiata_n)
);

// SUD (Verde: 21s, Pietoni V: 13s, Pietoni V_Int: 6s)
semafor #(.SEC_V(21), .SEC_V_P(13), .SEC_V_PI(6)) semafor_sud (
    .clk_i(clk_i), 
    .reset_n_i(reset_n_i), 
    .clk_div(clk_div), 
    .service_i(service_i),
    .start_i_auto(start_s_o), 
    .start_i_pietoni(pietoni_bt_i_s),
    .verde_auto_o(verde_auto_sud), 
    .galben_auto_o(galben_auto_sud), 
    .rosu_auto_o(rosu_auto_sud),
    .pietoni_o(pietoni_sud), 
    .secventa_incheiata_o(secventa_incheiata_s)
);

// EST (Verde: 21s, Pietoni V: 13s, Pietoni V_Int: 6s)
semafor #(.SEC_V(21), .SEC_V_P(13), .SEC_V_PI(6)) semafor_est (
    .clk_i(clk_i), 
    .reset_n_i(reset_n_i), 
    .clk_div(clk_div), 
    .service_i(service_i),
    .start_i_auto(start_e_o), 
    .start_i_pietoni(pietoni_bt_i_e),
    .verde_auto_o(verde_auto_est), 
    .galben_auto_o(galben_auto_est), 
    .rosu_auto_o(rosu_auto_est),
    .pietoni_o(pietoni_est), 
    .secventa_incheiata_o(secventa_incheiata_e)
);

// VEST (Verde: 27s, Pietoni V: 13s, Pietoni V_Int: 6s)
semafor #(.SEC_V(27), .SEC_V_P(13), .SEC_V_PI(6)) semafor_vest (
    .clk_i(clk_i), 
    .reset_n_i(reset_n_i), 
    .clk_div(clk_div), 
    .service_i(service_i),
    .start_i_auto(start_v_o), 
    .start_i_pietoni(pietoni_bt_i_v),
    .verde_auto_o(verde_auto_vest), 
    .galben_auto_o(galben_auto_vest), 
    .rosu_auto_o(rosu_auto_vest),
    .pietoni_o(pietoni_vest), 
    .secventa_incheiata_o(secventa_incheiata_v)
);

endmodule