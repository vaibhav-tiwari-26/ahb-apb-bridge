`timescale 1ns / 1ps

module APB_Interface (
    input wire PCLK,
    input wire PRESETn,
    input wire PSEL,
    input wire PENABLE,
    input wire PWRITE,
    input wire [31:0] PADDR,
    input wire [31:0] PWDATA,
    output reg [31:0] PRDATA
);

    // Create a tiny 16-word memory array for testing
    reg [31:0] memory [0:15];

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PRDATA <= 32'h0;
        end else begin
            // Valid APB Access Phase
            if (PSEL && PENABLE) begin
                if (PWRITE) begin
                    // Write the data into our dummy memory at the specific address
                    memory[PADDR[3:0]] <= PWDATA;
                end else begin
                    // Read the data out of our dummy memory
                    PRDATA <= memory[PADDR[3:0]];
                end
            end
        end
    end
endmodule