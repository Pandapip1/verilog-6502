`timescale 1ns/1ns

// Reset must not write: the three stack cycles of the NMOS reset
// sequence are reads.
module reset_write_test;
`include "harness.vh"

integer writes = 0, fetched = 0;

always @(posedge clk) begin
    if( AB == 16'h0400 && !WE ) fetched = 1;
    if( WE && !fetched ) writes = writes + 1;
end

initial begin
    load_common;
    prog({8'hea}, 1);
    run_reset;
    repeat( 40 ) @(posedge clk);
    check(fetched == 1 && writes == 0, "reset: no writes before the first fetch");
    $display("     writes during reset: %0d", writes);
    done;
end
endmodule
