`timescale 1ns/1ns

// JMP ($02FF) takes the high byte of the target from $0200, not $0300.
module jmp_indirect_test;
`include "harness.vh"

initial begin
    load_common;
    put(16'h02ff, 8'h00);
    put(16'h0200, 8'h08);
    put(16'h0300, 8'h09);
    put(16'h0800, 8'hee); put(16'h0801, 8'h15); put(16'h0802, 8'h02);   // INC $0215
    put(16'h0803, 8'h4c); put(16'h0804, 8'h03); put(16'h0805, 8'h08);   // JMP *
    put(16'h0900, 8'hee); put(16'h0901, 8'h16); put(16'h0902, 8'h02);   // INC $0216
    put(16'h0903, 8'h4c); put(16'h0904, 8'h03); put(16'h0905, 8'h09);   // JMP *
    prog({8'h6c, 8'hff, 8'h02}, 3);                     // JMP ($02FF)
    run_reset;
    repeat( 40 ) @(posedge clk);
    check(mem[16'h0215] == 1 && mem[16'h0216] == 0, "JMP ($02FF) goes to $0800");
    $display("     $0800 entries %0d, $0900 entries %0d", mem[16'h0215], mem[16'h0216]);
    done;
end
endmodule
