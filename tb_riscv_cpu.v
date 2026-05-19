// ============================================================
// Testbench - RISC-V RV32I Processor
// Tests: ALU ops, loads, stores, branches, jumps, LUI, AUIPC
// ============================================================
`timescale 1ns / 1ps

module tb_riscv_cpu;

    // ---- DUT signals ----
    reg         clk, rst;
    wire [31:0] pc_out, instr_out, alu_result_out;
    wire [31:0] reg_rs1_out, reg_rs2_out, reg_rd_out;
    wire        mem_read_out, mem_write_out;

    // ---- Instantiate DUT ----
    riscv_cpu dut (
        .clk           (clk),
        .rst           (rst),
        .pc_out        (pc_out),
        .instr_out     (instr_out),
        .alu_result_out(alu_result_out),
        .reg_rs1_out   (reg_rs1_out),
        .reg_rs2_out   (reg_rs2_out),
        .reg_rd_out    (reg_rd_out),
        .mem_read_out  (mem_read_out),
        .mem_write_out (mem_write_out)
    );

    // ---- Clock: 10ns period (100 MHz) ----
    initial clk = 0;
    always #5 clk = ~clk;

    // ---- Load hex program into instruction memory ----
    initial begin
        $readmemh("program.hex", dut.u_imem.mem);
    end

    // ---- VCD dump for waveform viewer ----
    initial begin
        $dumpfile("riscv_sim.vcd");
        $dumpvars(0, tb_riscv_cpu);
    end

    // ---- Test infrastructure ----
    integer cycle_count;
    integer pass_count;
    integer fail_count;

    task check_reg;
        input [4:0]  reg_id;
        input [31:0] expected;
        input [8*32-1:0] label;
        reg [31:0] actual;
        begin
            actual = dut.u_rf.registers[reg_id];
            if (actual === expected) begin
                $display("  [PASS] %0s : x%0d = 0x%08h (%0d)",
                         label, reg_id, actual, actual);
                pass_count = pass_count + 1;
            end else begin
                $display("  [FAIL] %0s : x%0d = 0x%08h, expected 0x%08h",
                         label, reg_id, actual, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        pass_count  = 0;
        fail_count  = 0;
        cycle_count = 0;

        rst = 1;
        repeat(3) @(posedge clk);
        @(negedge clk); rst = 0;

        $display("\n========================================");
        $display("   RISC-V RV32I Processor Simulation");
        $display("========================================");
        $display("  Tests: ADDI SUB ADD AND OR XOR SLT");
        $display("         SLLI SRLI SRAI LUI AUIPC");
        $display("         SW LW BEQ JAL\n");

        repeat(35) begin
            @(posedge clk);
            cycle_count = cycle_count + 1;
            $display("Cycle %2d | PC=0x%08h | INSTR=0x%08h | ALU=0x%08h | WB=0x%08h %s%s",
                     cycle_count,
                     pc_out, instr_out, alu_result_out, reg_rd_out,
                     mem_read_out  ? "| MEM_RD " : "",
                     mem_write_out ? "| MEM_WR " : "");
        end

        $display("\n--- Register File Verification ---");
        check_reg(1,  32'd5,        "ADDI  x1 = 5         ");
        check_reg(2,  32'd10,       "ADDI  x2 = 10        ");
        check_reg(3,  32'd15,       "ADD   x3 = x1+x2     ");
        check_reg(4,  32'd5,        "SUB   x4 = x2-x1     ");
        check_reg(5,  32'd0,        "AND   x5 = 5&10      ");
        check_reg(6,  32'd15,       "OR    x6 = 5|10      ");
        check_reg(7,  32'd15,       "XOR   x7 = 5^10      ");
        check_reg(8,  32'd1,        "SLT   x8 = 5<10      ");
        check_reg(9,  32'd20,       "SLLI  x9 = 5<<2      ");
        check_reg(10, 32'd10,       "SRLI  x10 = 20>>1    ");
        check_reg(11, 32'd10,       "SRAI  x11 = 20>>>1   ");
        check_reg(12, 32'h00001000, "LUI   x12 = 0x1000   ");
        check_reg(13, 32'h00000030, "AUIPC x13 = PC@0x30  ");
        check_reg(14, 32'd100,      "ADDI  x14 = 100 base ");
        check_reg(15, 32'd15,       "LW    x15 = mem[100] ");
        check_reg(16, 32'd42,       "BEQ   branch taken   ");
        check_reg(17, 32'h00000050, "JAL   x17 link=0x50  ");
        check_reg(18, 32'd0,        "JAL   x18=0 skipped  ");
        check_reg(19, 32'd55,       "JAL   x19=55 target  ");

        $display("\n--- Data Memory Verification ---");
        begin : mem_check
            reg [31:0] mem_val;
            mem_val = { dut.u_dmem.mem[103], dut.u_dmem.mem[102],
                        dut.u_dmem.mem[101], dut.u_dmem.mem[100] };
            if (mem_val === 32'd15) begin
                $display("  [PASS] SW/LW  : mem[100] = %0d", mem_val);
                pass_count = pass_count + 1;
            end else begin
                $display("  [FAIL] SW/LW  : mem[100] = %0d (expected 15)", mem_val);
                fail_count = fail_count + 1;
            end
        end

        $display("\n========================================");
        $display("  RESULTS: %0d PASSED  |  %0d FAILED", pass_count, fail_count);
        if (fail_count == 0)
            $display("  *** ALL TESTS PASSED - PROCESSOR OK! ***");
        else
            $display("  *** %0d TEST(S) FAILED ***", fail_count);
        $display("========================================\n");

        $finish;
    end

    initial begin
        #100000;
        $display("[WATCHDOG] Simulation timed out!");
        $finish;
    end

endmodule
