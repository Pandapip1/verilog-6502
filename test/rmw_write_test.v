`timescale 1ns/1ns

// A read-modify-write instruction writes the old value back, then the
// new value.
module rmw_write_test;
`include "harness.vh"

integer writes = 0;
reg [7:0] first, second;

always @(posedge clk)
    if( WE && AB == 16'h0230 ) begin
        if( writes == 0 ) first = DO;
        if( writes == 1 ) second = DO;
        writes = writes + 1;
    end

initial begin
    load_common;
    put(16'h0230, 8'h41);
    prog({8'hee, 8'h30, 8'h02}, 3);                     // INC $0230
    run_reset;
    repeat( 40 ) @(posedge clk);
    check(writes == 2 && first == 8'h41 && second == 8'h42, "INC writes $41 then $42");
    $display("     writes %0d: %02x %02x", writes, first, second);
    done;
end
endmodule
