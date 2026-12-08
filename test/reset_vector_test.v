`timescale 1ns/1ns

// Reset fetches the reset vector and runs the program there.
module reset_vector_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'ha9, 8'h5a, 8'h8d, 8'h20, 8'h02}, 5);       // LDA #$5A; STA $0220
    run_reset;
    repeat( 40 ) @(posedge clk);
    check(mem[16'h0220] == 8'h5a, "reset runs the program at the reset vector");
    done;
end
endmodule
