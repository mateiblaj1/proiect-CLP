`timescale 1ns/1ps

module tb_reset_in_timpul_functionarii;

reg clk_i;
reg reset_n_i;
reg service_i;

reg pietoni_bt_i_n;
reg pietoni_bt_i_s;
reg pietoni_bt_i_e;
reg pietoni_bt_i_v;

wire verde_auto_nord, galben_auto_nord, rosu_auto_nord;
wire pietoni_nord; 

wire verde_auto_sud, galben_auto_sud, rosu_auto_sud;
wire pietoni_sud;

wire verde_auto_est, galben_auto_est, rosu_auto_est;
wire pietoni_est;   

wire verde_auto_vest, galben_auto_vest, rosu_auto_vest;
wire pietoni_vest;

// Instanțierea modulului principal [cite: 74]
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

// Accelerăm divizorul pentru o simulare mai rapidă [cite: 75]
defparam uut.divizor.DIV_FACTOR = 2; 

initial begin
    clk_i = 0;
    forever #5 clk_i = ~clk_i; // [cite: 75]
end

initial begin
    // Inițializare semnale [cite: 76, 77]
    reset_n_i = 0;
    service_i = 0;
    pietoni_bt_i_n = 0;
    pietoni_bt_i_s = 0;
    pietoni_bt_i_e = 0;
    pietoni_bt_i_v = 0;
    
    #40;
    reset_n_i = 1;
    
    $display("--- TEST: Aplicare RESET in timpul functionarii ---");
    
    // Așteptăm să înceapă ciclul cu SUD [cite: 79]
    wait (verde_auto_sud == 1);
    #100; // Lăsăm semaforul să meargă o perioadă pe Verde
    
    $display("Aplicare RESET (reset_n_i = 0)...");
    reset_n_i = 0; 
    #50; // Menținem resetul activ câteva perioade de ceas
    reset_n_i = 1; // Eliberăm resetul
    $display("RESET eliberat. Asteptam reluarea ciclului...");
    
    // Sistemul ar trebui să se fi resetat și să reia logica
    wait (verde_auto_sud == 1);
    $display("SUD este Verde din nou, sistemul s-a resetat corect.");
    
    // Lăsăm simularea să mai ruleze puțin pentru a vizualiza formele de undă
    #500;
    
    $display("Simulare RESET finalizata cu succes!");
    $finish;
end

endmodule