`timescale 1ns / 1ps
`default_nettype none

// RECONSTRUCTED T3 switching payload. Each generated 1024x32 memory is
// intended to infer one 36-Kbit block RAM. Confirm mapping in Vivado.
module trojan_bram_hammer #(
    parameter NUM_BRAM=32
)(
    input wire clk,
    input wire on,
    input wire [1:0] intensity
);
    wire [NUM_BRAM-1:0] active = bank_enable;
    reg [9:0] addr=0;
    reg [31:0] pattern=32'hA5A5_5A5A;
    wire [NUM_BRAM-1:0] bank_enable;
    genvar b;
    generate
        for(b=0;b<NUM_BRAM;b=b+1) begin: blk
            (* ram_style="block", DONT_TOUCH="true" *) reg [31:0] mem [0:1023];
            reg [31:0] q;
            wire en = bank_enable[b];
            assign bank_enable[b]=on && ((intensity==0 && b<1) ||
                                         (intensity==1 && b<4) ||
                                         (intensity==2 && b<16) ||
                                         (intensity==3));
            always @(posedge clk) begin
                if(bank_enable[b]) begin
                    mem[addr] <= pattern ^ (32'h9E37_79B9 + b);
                    q <= mem[addr];
                end
            end
        end
    endgenerate
    always @(posedge clk) begin
        if(on) begin
            addr <= addr + 1'b1;
            pattern <= {pattern[30:0],pattern[31]} ^ 32'h0000_0001;
        end
    end
endmodule
`default_nettype wire
