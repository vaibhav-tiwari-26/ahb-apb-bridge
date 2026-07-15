`timescale 1ns / 1ps

module bridge_top (
    // System Signals
    input wire HCLK,
    input wire HRESETn,
    
    // AHB Slave Interface (Inputs from Master)
    input wire HSEL,
    input wire [31:0] HADDR,
    input wire [31:0] HWDATA,
    input wire HWRITE,
    input wire [1:0] HTRANS,
    
    // AHB Slave Interface (Outputs back to Master)
    output reg HREADY,
    output reg [31:0] HRDATA,
    output wire [1:0] HRESP,
    
    // APB Master Interface (Outputs to Peripheral)
    output reg [31:0] PADDR,
    output reg [31:0] PWDATA,
    output reg PSEL,
    output reg PENABLE,
    output reg PWRITE,
    
    // APB Master Interface (Inputs from Peripheral)
    input wire [31:0] PRDATA
);

    // AMBA HTRANS Encoding
    localparam TRANS_IDLE   = 2'b00;
    localparam TRANS_NONSEQ = 2'b10;

    // Bridge FSM States
    localparam ST_IDLE   = 2'b00;
    localparam ST_SETUP  = 2'b01;
    localparam ST_ENABLE = 2'b10;

    reg [1:0] state;
    reg [31:0] addr_reg;
    reg write_reg;

    // We only support OKAY response for this simple bridge
    assign HRESP = 2'b00; 

    always @(posedge HCLK or negedge HRESETn) begin
        if (!HRESETn) begin
            state <= ST_IDLE;
            HREADY <= 1'b1;
            PSEL <= 1'b0;
            PENABLE <= 1'b0;
            PADDR <= 32'h0;
            PWDATA <= 32'h0;
            PWRITE <= 1'b0;
            HRDATA <= 32'h0;
        end else begin
            case (state)
                ST_IDLE: begin
                    PSEL <= 1'b0;
                    PENABLE <= 1'b0;
                    HREADY <= 1'b1;
                    
                    // Valid AHB transfer detected
                    if (HSEL && (HTRANS == TRANS_NONSEQ)) begin
                        addr_reg <= HADDR;
                        write_reg <= HWRITE;
                        HREADY <= 1'b0; // Stall the AHB master
                        state <= ST_SETUP;
                    end
                end
                
                ST_SETUP: begin
                    PSEL <= 1'b1;
                    PENABLE <= 1'b0;
                    PADDR <= addr_reg;
                    PWRITE <= write_reg;
                    
                    // AHB data phase aligns with APB setup phase for writes
                    if (write_reg) begin
                        PWDATA <= HWDATA; 
                    end
                    state <= ST_ENABLE;
                end
                
                ST_ENABLE: begin
                    PENABLE <= 1'b1;
                    
                    // Capture read data from APB peripheral
                    if (!write_reg) begin
                        HRDATA <= PRDATA;
                    end
                    
                    // Release the stall and return to IDLE
                    HREADY <= 1'b1; 
                    state <= ST_IDLE;
                end
                
                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule