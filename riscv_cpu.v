`timescale 1ns/1ps
// ============================================================
// RISC-V RV32I Single-Cycle Processor - Top Level
// Supports: R, I, S, B, U, J type instructions
// All 37 base integer instructions
// ============================================================
module riscv_cpu (
    input         clk,
    input         rst,
    // Debug outputs (visible in simulation/ILA)
    output [31:0] pc_out,
    output [31:0] instr_out,
    output [31:0] alu_result_out,
    output [31:0] reg_rs1_out,
    output [31:0] reg_rs2_out,
    output [31:0] reg_rd_out,
    output        mem_read_out,
    output        mem_write_out
);

    // ---- Program Counter ----
    reg  [31:0] pc;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4 = pc + 4;

    // ---- Instruction Fetch ----
    wire [31:0] instr;
    instr_mem u_imem (
        .addr  (pc),
        .instr (instr)
    );

    // ---- Decode fields ----
    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    // ---- Control Signals ----
    wire        reg_write, mem_read, mem_write;
    wire        mem_to_reg, alu_src, branch, jump, jalr, auipc;
    wire [3:0]  alu_ctrl;

    control_unit u_ctrl (
        .opcode    (opcode),
        .funct3    (funct3),
        .funct7    (funct7),
        .reg_write (reg_write),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src   (alu_src),
        .branch    (branch),
        .jump      (jump),
        .jalr      (jalr),
        .auipc     (auipc),
        .alu_ctrl  (alu_ctrl)
    );

    // ---- Register File ----
    wire [31:0] rs1_data, rs2_data;
    wire [31:0] wb_data; // Write-back mux output

    reg_file u_rf (
        .clk       (clk),
        .rst       (rst),
        .rs1_addr  (rs1),
        .rs2_addr  (rs2),
        .rs1_data  (rs1_data),
        .rs2_data  (rs2_data),
        .rd_addr   (rd),
        .rd_data   (wb_data),
        .reg_write (reg_write)
    );

    // ---- Immediate Generator ----
    wire [31:0] imm;
    imm_gen u_immgen (
        .instr   (instr),
        .imm_out (imm)
    );

    // ---- ALU Input Mux ----
    // AUIPC uses PC as operand A; otherwise rs1_data
    wire [31:0] alu_a = auipc ? pc : rs1_data;
    wire [31:0] alu_b = alu_src ? imm : rs2_data;

    // ---- ALU ----
    wire [31:0] alu_result;
    wire        alu_zero;

    alu u_alu (
        .a        (alu_a),
        .b        (alu_b),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result),
        .zero     (alu_zero)
    );

    // ---- Branch Unit ----
    wire branch_taken;
    branch_unit u_branch (
        .rs1         (rs1_data),
        .rs2         (rs2_data),
        .funct3      (funct3),
        .branch      (branch),
        .branch_taken(branch_taken)
    );

    // ---- Data Memory ----
    wire [31:0] mem_rd_data;
    data_mem u_dmem (
        .clk       (clk),
        .addr      (alu_result),
        .wr_data   (rs2_data),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .funct3    (funct3),
        .rd_data   (mem_rd_data)
    );

    // ---- Write-Back Mux ----
    // mem_to_reg=1 -> load from memory
    // jump=1       -> write PC+4 (link register)
    // else         -> ALU result
    assign wb_data = jump      ? pc_plus4    :
                     mem_to_reg? mem_rd_data : alu_result;

    // ---- Next PC Logic ----
    wire [31:0] branch_target = pc + imm;          // PC-relative branch
    wire [31:0] jal_target    = pc + imm;           // PC-relative JAL
    wire [31:0] jalr_target   = (rs1_data + imm) & 32'hFFFF_FFFE; // JALR (LSB cleared)

    assign pc_next = jalr       ? jalr_target   :
                     jump       ? jal_target    :
                     branch_taken? branch_target : pc_plus4;

    // ---- PC Register ----
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'h0000_0000;
        else
            pc <= pc_next;
    end

    // ---- Debug Output Assignments ----
    assign pc_out         = pc;
    assign instr_out      = instr;
    assign alu_result_out = alu_result;
    assign reg_rs1_out    = rs1_data;
    assign reg_rs2_out    = rs2_data;
    assign reg_rd_out     = wb_data;
    assign mem_read_out   = mem_read;
    assign mem_write_out  = mem_write;

endmodule
