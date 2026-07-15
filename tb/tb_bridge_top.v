`timescale 1ns / 1ps

module tb_bridge_top();

    // System Signals
    reg HCLK;
    reg HRESETn;

    // AHB Bus Wires
    wire [31:0] HADDR;
    wire [31:0] HWDATA;
    wire [31:0] HRDATA;
    wire [1:0]  HTRANS;
    wire [1:0]  HRESP;
    wire        HWRITE;
    wire        HREADY;
    wire        HSEL;

    // APB Bus Wires
    wire [31:0] PADDR;
    wire [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire        PSEL;    
    wire        PENABLE;
    wire        PWRITE;

    // Clock Generation
    initial begin
        HCLK = 0;
        forever #5 HCLK = ~HCLK; 
    end

    // Reset Sequence
    initial begin
        HRESETn = 0;
        #20;
        HRESETn = 1;
    end

    // Instantiate Master
    AHB_Master u_ahb_master (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .HREADY(HREADY),
        .HRDATA(HRDATA),
        .HSEL(HSEL),
        .HADDR(HADDR),
        .HWDATA(HWDATA),
        .HWRITE(HWRITE),
        .HTRANS(HTRANS)
    );

    // Instantiate Bridge
    bridge_top u_bridge_top (
        .HCLK(HCLK),
        .HRESETn(HRESETn),
        .HSEL(HSEL),
        .HADDR(HADDR),
        .HWDATA(HWDATA),
        .HWRITE(HWRITE),
        .HTRANS(HTRANS),
        .HREADY(HREADY),
        .HRDATA(HRDATA),
        .HRESP(HRESP),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PRDATA(PRDATA)
    );

    // Instantiate Slave
    APB_Interface u_apb_slave (
        .PCLK(HCLK),      
        .PRESETn(HRESETn),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PRDATA(PRDATA)
    );

endmodule