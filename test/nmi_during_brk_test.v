`timescale 1ns/1ns

// An NMI edge at the end of BRK2, after the vector was chosen, must be
// taken after the BRK. An NMI edge in BRK0 takes over the BRK vector,
// as on the NMOS 6502.
module nmi_during_brk_test;
`include "harness.vh"

initial begin
    load_common;
    prog({8'h78, 8'ha2, 8'hff, 8'h9a, 8'h00, 8'hea}, 6); // SEI; LDX #$FF; TXS; BRK; .byte $EA
    run_reset;
    wait( u.state == u.BRK2 && !u.res );
    @(negedge clk) NMI = 1;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0213] == 1 && mem[16'h0214] == 1, "NMI during BRK2 is taken after the BRK");
    $display("     BRK entries %0d, NMI entries %0d", mem[16'h0213], mem[16'h0214]);

    load_common;
    prog({8'h78, 8'ha2, 8'hff, 8'h9a, 8'h00, 8'hea}, 6);
    run_reset;
    wait( u.state == u.BRK0 && !u.res );
    @(negedge clk) NMI = 1;
    repeat( 120 ) @(posedge clk);
    check(mem[16'h0213] == 0 && mem[16'h0214] == 1, "NMI during BRK0 takes the NMI vector");
    $display("     BRK entries %0d, NMI entries %0d", mem[16'h0213], mem[16'h0214]);
    done;
end
endmodule
