`timescale 1ns/1ps
// ============================================================
// Register File - 32 x 32-bit registers (x0 hardwired to 0)
// 2 async read ports, 1 sync write port
// ============================================================
module reg_file (
    input         clk,
    input         rst,
    // Read ports
    input  [4:0]  rs1_addr,
    input  [4:0]  rs2_addr,
    output [31:0] rs1_data,
    output [31:0] rs2_data,
    // Write port
    input  [4:0]  rd_addr,
    input  [31:0] rd_data,
    input         reg_write
);

    reg [31:0] registers [0:31];
    integer i;

    // x0 is always 0, initialize all regs
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end else if (reg_write && rd_addr != 5'b0) begin
            registers[rd_addr] <= rd_data;
        end
    end

    // Async read; x0 always reads 0
    assign rs1_data = (rs1_addr == 5'b0) ? 32'b0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'b0) ? 32'b0 : registers[rs2_addr];

endmodule
