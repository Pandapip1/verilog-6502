`timescale 1ns/1ns

// BRK changes only I and S. The byte after BRK ($69, ADC #) must not
// change C or V, and with D=1 must not BCD adjust the stack pointer.
module brk_flags_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'h38, 8'hb8, 8'hf8, 8'ha9, 8'h99,             // SEC; CLV; SED; LDA #$99
          8'ha2, 8'hff, 8'h9a, 8'h00, 8'h69}, 10);      // LDX #$FF; TXS; BRK; .byte $69
    run_reset;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0213] == 1 && mem[16'h0212][0] == 1 && mem[16'h0212][6] == 0, "BRK keeps C and V");
    check(mem[16'h0210] == 8'hfc, "BRK leaves S = $FC");
    $display("     entries %0d, S %02x, handler P %02x", mem[16'h0213], mem[16'h0210], mem[16'h0212]);
    done;
end
endmodule
