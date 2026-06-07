`timescale 1ns/1ps

module tb_modul_general_intersectie;

reg clk_i;
reg reset_n_i;
reg service_i;

reg pietoni_bt_i_n;
reg pietoni_bt_i_s;
reg pietoni_bt_i_e;
reg pietoni_bt_i_v;

wire verde_auto_nord, galben_auto_nord, rosu_auto_nord;
wire pietoni_nord; // Linie unică acum

wire verde_auto_sud, galben_auto_sud, rosu_auto_sud;
wire pietoni_sud;   // Linie unică acum

wire verde_auto_est, galben_auto_est, rosu_auto_est;
wire pietoni_est;   // Linie unică acum

wire verde_auto_vest, galben_auto_vest, rosu_auto_vest;
wire pietoni_vest;  // Linie unică acum

modul_general_intersectie uut (
    .clk_i(clk_i),
    .reset_n_i(reset_n_i),
    .service_i(service_i),
    
    .pietoni_bt_i_n(pietoni_bt_i_n),
    .pietoni_bt_i_s(pietoni_bt_i_s),
    .pietoni_bt_i_e(pietoni_bt_i_e),
    .pietoni_bt_i_v(pietoni_bt_i_v),
    
    .verde_auto_nord(verde_auto_nord), .galben_auto_nord(galben_auto_nord), .rosu_auto_nord(rosu_auto_nord),
    .pietoni_nord(pietoni_nord),
    
    .verde_auto_sud(verde_auto_sud), .galben_auto_sud(galben_auto_sud), .rosu_auto_sud(rosu_auto_sud),
    .pietoni_sud(pietoni_sud),
    
    .verde_auto_est(verde_auto_est), .galben_auto_est(galben_auto_est), .rosu_auto_est(rosu_auto_est),
    .pietoni_est(pietoni_est),
    
    .verde_auto_vest(verde_auto_vest), .galben_auto_vest(galben_auto_vest), .rosu_auto_vest(rosu_auto_vest),
    .pietoni_vest(pietoni_vest)
);

defparam uut.divizor.DIV_FACTOR = 2; // [cite: 265]

initial begin
    clk_i = 0;
    forever #5 clk_i = ~clk_i; // [cite: 267]
end

initial begin
    reset_n_i = 0;
    service_i = 0;
    pietoni_bt_i_n = 0;
    pietoni_bt_i_s = 0;
    pietoni_bt_i_e = 0;
    pietoni_bt_i_v = 0;
    #40;
    reset_n_i = 1;
    #10;

    // --- NORD ---
    wait (verde_auto_nord == 1);
    #200; 
    pietoni_bt_i_n = 1; #40; pietoni_bt_i_n = 0; 
    
    // --- SUD ---
    wait (verde_auto_sud == 1);
    #200;
    pietoni_bt_i_s = 1; #40; pietoni_bt_i_s = 0; 

    // --- EST ---
    wait (verde_auto_est == 1);
    #200;
    pietoni_bt_i_e = 1; #40; pietoni_bt_i_e = 0; 
    
    // --- VEST ---
    wait (verde_auto_vest == 1);
    #200;
    pietoni_bt_i_v = 1; #40; pietoni_bt_i_v = 0; 

    #1000;
    $display("Simulare finalizată cu succes!");
    $finish;
end

endmodule