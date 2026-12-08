`timescale 1ns/1ns

// BRK executed with I=1 while IRQ is held high must push B=1.
module brk_b_flag_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'h78, 8'ha2, 8'hff, 8'h9a, 8'h00, 8'hea}, 6); // SEI; LDX #$FF; TXS; BRK; .byte $EA
    run_reset;
    IRQ = 1;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0213] == 1 && mem[16'h0211][4] == 1, "BRK with IRQ high pushes B=1");
    $display("     entries %0d, pushed P %02x", mem[16'h0213], mem[16'h0211]);
    done;
end
endmodule
