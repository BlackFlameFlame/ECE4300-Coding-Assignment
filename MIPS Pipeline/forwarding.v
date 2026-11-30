`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 03:37:13 PM
// Design Name: 
// Module Name: forwarding
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module forwarding(
    // EX/MEM pipeline register inputs
    input wire EX_MEM_RegWrite,
    input wire EX_MEM_MemToReg,
    input wire [4:0] EX_MEM_RegisterRd,
    
    // MEM/WB pipeline register inputs
    input wire MEM_WB_RegWrite,
    input wire [4:0] MEM_WB_RegisterRd,
    
    // ID/EX source registers
    input wire [4:0] ID_EX_RegisterRs,
    input wire [4:0] ID_EX_RegisterRt,
    
    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
    
    );
    
   always @(*) begin

        // Default: Use values from ID/EX
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // Forward operand A from EX/MEM
        if (EX_MEM_RegWrite &&
            !EX_MEM_MemToReg &&
            (EX_MEM_RegisterRd != 5'd0) &&
            (EX_MEM_RegisterRd == ID_EX_RegisterRs))
        begin
            ForwardA = 2'b10;
        end

        // Forward operand A from MEM/WB
        else if (MEM_WB_RegWrite &&
                 (MEM_WB_RegisterRd != 5'd0) &&
                 (MEM_WB_RegisterRd == ID_EX_RegisterRs))
        begin
            ForwardA = 2'b01;
        end

        // Forward operand B from EX/MEM
        if (EX_MEM_RegWrite &&
            !EX_MEM_MemToReg &&
            (EX_MEM_RegisterRd != 5'd0) &&
            (EX_MEM_RegisterRd == ID_EX_RegisterRt))
        begin
            ForwardB = 2'b10;
        end

        // Forward operand B from MEM/WB
        else if (MEM_WB_RegWrite &&
                 (MEM_WB_RegisterRd != 5'd0) &&
                 (MEM_WB_RegisterRd == ID_EX_RegisterRt))
        begin
            ForwardB = 2'b01;
        end

    end
endmodule
