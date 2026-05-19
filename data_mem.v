`timescale 1ns/1ps
// ============================================================
// Data Memory - RAM, byte-addressable, 256 words (1KB)
// Supports byte, halfword, word loads and stores
// ============================================================
module data_mem (
    input         clk,
    input  [31:0] addr,
    input  [31:0] wr_data,
    input         mem_read,
    input         mem_write,
    input  [2:0]  funct3,   // Determines load/store width
    output reg [31:0] rd_data
);

    reg [7:0] mem [0:1023]; // Byte-addressable 1KB
    wire [9:0] byte_addr = addr[9:0];

    integer k;
    initial begin
        for (k = 0; k < 1024; k = k + 1)
            mem[k] = 8'h00;
    end

    // Synchronous Write
    always @(posedge clk) begin
        if (mem_write) begin
            case (funct3)
                3'b000: // SB - Store Byte
                    mem[byte_addr] <= wr_data[7:0];
                3'b001: begin // SH - Store Halfword
                    mem[byte_addr]   <= wr_data[7:0];
                    mem[byte_addr+1] <= wr_data[15:8];
                end
                3'b010: begin // SW - Store Word
                    mem[byte_addr]   <= wr_data[7:0];
                    mem[byte_addr+1] <= wr_data[15:8];
                    mem[byte_addr+2] <= wr_data[23:16];
                    mem[byte_addr+3] <= wr_data[31:24];
                end
                default: ;
            endcase
        end
    end

    // Asynchronous Read with sign extension
    always @(*) begin
        rd_data = 32'b0;
        if (mem_read) begin
            case (funct3)
                3'b000: // LB - Load Byte (sign-extend)
                    rd_data = {{24{mem[byte_addr][7]}}, mem[byte_addr]};
                3'b001: // LH - Load Halfword (sign-extend)
                    rd_data = {{16{mem[byte_addr+1][7]}}, mem[byte_addr+1], mem[byte_addr]};
                3'b010: // LW - Load Word
                    rd_data = {mem[byte_addr+3], mem[byte_addr+2], mem[byte_addr+1], mem[byte_addr]};
                3'b100: // LBU - Load Byte Unsigned
                    rd_data = {24'b0, mem[byte_addr]};
                3'b101: // LHU - Load Halfword Unsigned
                    rd_data = {16'b0, mem[byte_addr+1], mem[byte_addr]};
                default: rd_data = 32'b0;
            endcase
        end
    end

endmodule
