`timescale 1ns/1ps
module alu32 (
    input wire clk,
    input wire rst,
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [2:0] opcode,
    output reg [31:0] result
);
reg [31:0] a_reg;
reg [31:0] b_reg;
reg [2:0] opcode_reg;
reg [31:0] alu_out;
always @(posedge clk) begin
    if (rst) begin
        a_reg      <= 32'd0;
        b_reg      <= 32'd0;
        opcode_reg <= 3'd0;
    end
    else begin
        a_reg      <= a;
        b_reg      <= b;
        opcode_reg <= opcode;
    end
end 
always @(*) begin
    case (opcode_reg)

        3'b000: alu_out = a_reg + b_reg;
        3'b001: alu_out = a_reg - b_reg;
        3'b010: alu_out = a_reg & b_reg;
        3'b011: alu_out = a_reg | b_reg;
        3'b100: alu_out = a_reg ^ b_reg;
        3'b101: alu_out = ~a_reg;
        3'b110: alu_out = a_reg << b_reg[4:0];
        3'b111: alu_out = a_reg >> b_reg[4:0];

        default: alu_out = 32'd0;

    endcase
end
always @(posedge clk) begin
    if (rst) begin
        result <= 32'd0;
    end
    else begin
        result <= alu_out;
    end
end
endmodule