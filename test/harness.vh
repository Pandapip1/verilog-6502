/*
 * Shared test harness, included by each test module (test/name_test.v).
 *
 * Gives a cpu instance with 64K of synchronous RAM, interrupt and reset
 * vectors, a BRK/IRQ handler at $0600 and an NMI handler at $0700, and
 * tasks to load a program at $0400 and check results.
 *
 * BRK/IRQ handler: INC $0213; S -> $0210; pushed P -> $0211; P -> $0212
 * NMI handler:     INC $0214; RTI
 */

reg clk = 0, reset = 1, IRQ = 0, NMI = 0, RDY = 1;
reg  [7:0] DI;
wire [15:0] AB;
wire [7:0] DO;
wire WE;
reg  [7:0] mem [0:65535];
integer fails = 0;

cpu u( .clk(clk), .reset(reset), .AB(AB), .DI(DI), .DO(DO), .WE(WE),
       .IRQ(IRQ), .NMI(NMI), .RDY(RDY) );

always #5 clk = ~clk;

always @(posedge clk) begin
    if( WE ) mem[AB] <= DO;
    DI <= mem[AB];
end

task put( input [15:0] a, input [7:0] b );
    mem[a] = b;
endtask

task load_common;
integer i;
begin
    for( i = 0; i < 65536; i = i + 1 ) mem[i] = 8'hea;
    for( i = 16'h0100; i < 16'h0200; i = i + 1 ) mem[i] = 8'ha5;
    for( i = 16'h0200; i < 16'h0300; i = i + 1 ) mem[i] = 8'h00;
    put(16'hfffa, 8'h00); put(16'hfffb, 8'h07);                         // NMI     -> $0700
    put(16'hfffc, 8'h00); put(16'hfffd, 8'h04);                         // RESET   -> $0400
    put(16'hfffe, 8'h00); put(16'hffff, 8'h06);                         // IRQ/BRK -> $0600
    put(16'h0600, 8'hee); put(16'h0601, 8'h13); put(16'h0602, 8'h02);   // INC $0213
    put(16'h0603, 8'hba);                                               // TSX
    put(16'h0604, 8'h8e); put(16'h0605, 8'h10); put(16'h0606, 8'h02);   // STX $0210
    put(16'h0607, 8'h68);                                               // PLA
    put(16'h0608, 8'h8d); put(16'h0609, 8'h11); put(16'h060a, 8'h02);   // STA $0211
    put(16'h060b, 8'h08);                                               // PHP
    put(16'h060c, 8'h68);                                               // PLA
    put(16'h060d, 8'h8d); put(16'h060e, 8'h12); put(16'h060f, 8'h02);   // STA $0212
    put(16'h0610, 8'h4c); put(16'h0611, 8'h10); put(16'h0612, 8'h06);   // JMP *
    put(16'h0700, 8'hee); put(16'h0701, 8'h14); put(16'h0702, 8'h02);   // INC $0214
    put(16'h0703, 8'h40);                                               // RTI
end
endtask

/*
 * Load n bytes (first byte in the most significant position) at $0400,
 * followed by JMP *
 */
task prog( input [8*32-1:0] bytes, input integer n );
integer k;
begin
    for( k = 0; k < n; k = k + 1 )
        put(16'h0400 + k, bytes[8*(n-1-k) +: 8]);
    put(16'h0400 + n, 8'h4c);
    put(16'h0401 + n, (16'h0400 + n) & 8'hff);
    put(16'h0402 + n, 8'h04);
end
endtask

task run_reset;
begin
    IRQ = 0; NMI = 0; reset = 1;
    repeat( 4 ) @(posedge clk);
    @(negedge clk) reset = 0;
end
endtask

task check( input ok, input [8*64-1:0] name );
begin
    if( ok )
        $display("PASS %0s", name);
    else begin
        $display("FAIL %0s", name);
        fails = fails + 1;
    end
end
endtask

task done;
begin
    $display("DONE %0d failed", fails);
    $finish;
end
endtask
