`timescale 1ns/1ns

// An ADC directly after SED or CLD runs in the new decimal mode.
module decimal_mode_switch_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'h18, 8'ha9, 8'h58, 8'hf8, 8'h69, 8'h46, 8'h8d, 8'h20, 8'h02,   // CLC; LDA #$58; SED; ADC #$46; STA $0220
          8'h18, 8'ha9, 8'h09, 8'hd8, 8'h69, 8'h01, 8'h8d, 8'h21, 8'h02},  // CLC; LDA #$09; CLD; ADC #$01; STA $0221
         18);
    run_reset;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0220] == 8'h04, "SED; ADC is decimal ($58+$46=$04)");
    check(mem[16'h0221] == 8'h0a, "CLD; ADC is binary ($09+$01=$0A)");
    $display("     after SED %02x, after CLD %02x", mem[16'h0220], mem[16'h0221]);
    done;
end
endmodule
