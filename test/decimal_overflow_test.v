`timescale 1ns/1ns

// Decimal ADC takes V from the binary sum before the high nibble is
// adjusted: $50+$50 gives $00 with C=1 and V=1 on the NMOS 6502.
module decimal_overflow_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'ha2, 8'hff, 8'h9a, 8'hf8, 8'h18,             // LDX #$FF; TXS; SED; CLC
          8'ha9, 8'h50, 8'h69, 8'h50,                   // LDA #$50; ADC #$50
          8'h8d, 8'h22, 8'h02, 8'h08, 8'h68,            // STA $0222; PHP; PLA
          8'h8d, 8'h23, 8'h02}, 17);                    // STA $0223
    run_reset;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0222] == 8'h00 && mem[16'h0223][0] == 1, "$50+$50 decimal is $00 with C=1");
    check(mem[16'h0223][6] == 1, "$50+$50 decimal sets V");
    $display("     A %02x, P %02x", mem[16'h0222], mem[16'h0223]);
    done;
end
endmodule
