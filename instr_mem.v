`timescale 1ns/1ps
// ============================================================
// Instruction Memory - ROM, word-addressable, 256 words (1KB)
// Pre-loaded with a test program via $readmemh
// ============================================================
module instr_mem (
    input  [31:0] addr,
    output [31:0] instr
);

    reg [31:0] mem [0:255]; // 256 x 32-bit words

    initial begin
        $readmemh("program.hex", mem);
    end

    // Word-aligned access (byte addr >> 2)
    assign instr = mem[addr[9:2]];

endmodule
