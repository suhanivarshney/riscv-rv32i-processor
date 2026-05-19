`timescale 1ns/1ps
// ============================================================
// Immediate Generator - Sign-extends immediate for all formats
// Supports I, S, B, U, J type immediates
// ============================================================
module imm_gen (
    input  [31:0] instr,
    output reg [31:0] imm_out
);

    wire [6:0] opcode = instr[6:0];

    // Opcode constants
    localparam OP_IMM   = 7'b0010011; // I-type ALU
    localparam OP_LOAD  = 7'b0000011; // I-type Load
    localparam OP_STORE = 7'b0100011; // S-type
    localparam OP_BRANCH= 7'b1100011; // B-type
    localparam OP_LUI   = 7'b0110111; // U-type
    localparam OP_AUIPC = 7'b0010111; // U-type
    localparam OP_JAL   = 7'b1101111; // J-type
    localparam OP_JALR  = 7'b1100111; // I-type

    always @(*) begin
        case (opcode)
            OP_IMM, OP_LOAD, OP_JALR: // I-type
                imm_out = {{20{instr[31]}}, instr[31:20]};

            OP_STORE: // S-type
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            OP_BRANCH: // B-type
                imm_out = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

            OP_LUI, OP_AUIPC: // U-type
                imm_out = {instr[31:12], 12'b0};

            OP_JAL: // J-type
                imm_out = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

            default: imm_out = 32'b0;
        endcase
    end

endmodule
