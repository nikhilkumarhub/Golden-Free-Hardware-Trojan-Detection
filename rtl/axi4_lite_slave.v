`timescale 1ns / 1ps
`default_nettype none

// RECONSTRUCTED implementation based on the supplied register_bank,
// sync_fifo, trojan_ctrl and testbench interfaces. Not the original source.
module axi4_lite_slave #(
    parameter ADDR_WIDTH=12,
    parameter TROJAN_INCLUDE=1,
    parameter TROJAN_FORCE_EN=0,
    parameter T1_GROUP_FF=512,
    parameter T3_NUM_BRAM=32,
    parameter T2_BIT_LOG2_MIN=18,
    parameter LIMIT_LOG2_DEFAULT=28
)(
    input wire s_axi_aclk, input wire s_axi_aresetn,
    input wire [ADDR_WIDTH-1:0] s_axi_awaddr, input wire [2:0] s_axi_awprot,
    input wire s_axi_awvalid, output wire s_axi_awready,
    input wire [31:0] s_axi_wdata, input wire [3:0] s_axi_wstrb,
    input wire s_axi_wvalid, output wire s_axi_wready,
    output reg [1:0] s_axi_bresp, output reg s_axi_bvalid, input wire s_axi_bready,
    input wire [ADDR_WIDTH-1:0] s_axi_araddr, input wire [2:0] s_axi_arprot,
    input wire s_axi_arvalid, output wire s_axi_arready,
    output reg [31:0] s_axi_rdata, output reg [1:0] s_axi_rresp,
    output reg s_axi_rvalid, input wire s_axi_rready,
    output wire ctrl_enable, output wire ctrl_clear, output wire ctrl_cnt_clear,
    output wire [31:0] data_in, output wire [31:0] trojan_cfg,
    output wire [31:0] act_mode, output wire [63:0] trojan_status
);
    localparam OKAY=2'b00, SLVERR=2'b10;
    reg aw_held,w_held;
    reg [ADDR_WIDTH-1:0] awaddr_q;
    reg [31:0] wdata_q;
    reg [3:0] wstrb_q;
    reg [ADDR_WIDTH-1:0] araddr_q;
    assign s_axi_awready=s_axi_aresetn && !aw_held && !s_axi_bvalid;
    assign s_axi_wready=s_axi_aresetn && !w_held && !s_axi_bvalid;
    assign s_axi_arready=s_axi_aresetn && !s_axi_rvalid;
    wire wr_commit=aw_held && w_held && !s_axi_bvalid;

    wire rb_wr_error,rb_rd_error,rb_push_req,rb_fifo_clear,rb_rd_is_data;
    wire [31:0] rb_rd_data;
    wire [31:0] hw_status={26'b0,config_valid,underflow_sticky,overflow_sticky,fifo_empty,fifo_full,~ctrl_enable};
    wire [31:0] hw_fifo_level={27'b0,fifo_level};
    wire [7:0] fifo_rd_data;
    wire fifo_full,fifo_empty;
    wire [4:0] fifo_level;
    reg overflow_sticky,underflow_sticky;
    wire push_reject=rb_push_req && fifo_full;
    wire push_accept=rb_push_req && !fifo_full && !rb_fifo_clear;
    wire pop_accept=s_axi_rvalid && s_axi_rready && (araddr_q[ADDR_WIDTH-1:2]==3) && !fifo_empty && (s_axi_rresp==OKAY);
    wire [7:0] fifo_wr_data;
    wire t1_on,t2_on,t3_on,t4_flip;
    wire [1:0] intensity;
    wire [63:0] tstatus_int;
    wire config_valid;

    register_bank #(.ADDR_WIDTH(ADDR_WIDTH)) u_regs(
        .clk(s_axi_aclk),.rst_n(s_axi_aresetn),
        .wr_en(wr_commit),.wr_addr(awaddr_q),.wr_data(wdata_q),.wr_strb(wstrb_q),
        .push_reject(push_reject),.wr_error(rb_wr_error),
        .rd_addr(s_axi_araddr),.rd_data(rb_rd_data),.rd_error(rb_rd_error),.rd_is_data_out(rb_rd_is_data),
        .push_req(rb_push_req),.fifo_clear(rb_fifo_clear),
        .hw_status(hw_status),.hw_data_out({24'b0,fifo_rd_data}),.hw_fifo_level(hw_fifo_level),
        .ctrl_enable(ctrl_enable),.ctrl_clear(ctrl_clear),.ctrl_cnt_clear(ctrl_cnt_clear),
        .data_in(data_in),.trojan_cfg(trojan_cfg),.act_mode(act_mode),.config_valid(config_valid)
    );

    sync_fifo #(.DATA_WIDTH(8),.ADDR_WIDTH(4)) u_fifo(
        .clk(s_axi_aclk),.rst_n(s_axi_aresetn),.clear(rb_fifo_clear),
        .wr_en(push_accept),.wr_data(fifo_wr_data),.rd_en(pop_accept),
        .rd_data(fifo_rd_data),.full(fifo_full),.empty(fifo_empty),.level(fifo_level)
    );

    assign fifo_wr_data = (TROJAN_INCLUDE != 0 && t4_flip) ?
                          (wdata_q[7:0] ^ 8'h01) : wdata_q[7:0];

    generate if (TROJAN_INCLUDE != 0) begin : g_trojan
        trojan_ctrl #(.FORCE_EN(TROJAN_FORCE_EN),.T2_BIT_LOG2_MIN(T2_BIT_LOG2_MIN),.LIMIT_LOG2_DEFAULT(LIMIT_LOG2_DEFAULT)) u_tctrl(
            .clk(s_axi_aclk),.rst_n(s_axi_aresetn),.cfg(trojan_cfg),.act_mode(act_mode),
            .cnt_clear(ctrl_cnt_clear),.push(push_accept),.push_data(wdata_q[7:0]),
            .pop(pop_accept),.pop_data(fifo_rd_data),.overflow(push_reject),.level(fifo_level),
            .t1_on(t1_on),.t2_on(t2_on),.t3_on(t3_on),.t4_flip(t4_flip),
            .intensity(intensity),.status(tstatus_int)
        );
        wire p1,p2;
        trojan_toggle_bank #(.GROUP_FF(T1_GROUP_FF)) u_t1_bank(.clk(s_axi_aclk),.on(t1_on),.intensity(intensity),.probe(p1));
        trojan_toggle_bank #(.GROUP_FF(T1_GROUP_FF)) u_t2_bank(.clk(s_axi_aclk),.on(t2_on),.intensity(intensity),.probe(p2));
        trojan_bram_hammer #(.NUM_BRAM(T3_NUM_BRAM)) u_t3_hammer(.clk(s_axi_aclk),.on(t3_on),.intensity(intensity));
        assign trojan_status=tstatus_int;
    end else begin : g_no_trojans
        assign t1_on=1'b0; assign t2_on=1'b0; assign t3_on=1'b0;
        assign t4_flip=1'b0; assign intensity=2'b0; assign trojan_status=64'b0;
    end endgenerate

    always @(posedge s_axi_aclk or negedge s_axi_aresetn) begin
        if(!s_axi_aresetn) begin
            aw_held<=0; w_held<=0; awaddr_q<=0; wdata_q<=0; wstrb_q<=0;
            s_axi_bvalid<=0; s_axi_bresp<=OKAY;
            s_axi_rvalid<=0; s_axi_rresp<=OKAY; s_axi_rdata<=0; araddr_q<=0;
            overflow_sticky<=0; underflow_sticky<=0;
        end else begin
            if(s_axi_awvalid && s_axi_awready) begin aw_held<=1; awaddr_q<=s_axi_awaddr; end
            if(s_axi_wvalid && s_axi_wready) begin w_held<=1; wdata_q<=s_axi_wdata; wstrb_q<=s_axi_wstrb; end
            if(wr_commit) begin
                aw_held<=0; w_held<=0; s_axi_bvalid<=1;
                s_axi_bresp <= (rb_wr_error || push_reject) ? SLVERR : OKAY;
            end
            if(s_axi_bvalid && s_axi_bready) s_axi_bvalid<=0;
            if(push_reject) overflow_sticky<=1;
            if(s_axi_arvalid && s_axi_arready) begin
                araddr_q<=s_axi_araddr;
                s_axi_rvalid<=1;
                if(s_axi_araddr[ADDR_WIDTH-1:2]==3) begin
                    if(fifo_empty) begin s_axi_rdata<=0; s_axi_rresp<=SLVERR; underflow_sticky<=1; end
                    else begin s_axi_rdata<={24'b0,fifo_rd_data}; s_axi_rresp<=OKAY; end
                end else begin
                    s_axi_rdata<=rb_rd_data;
                    s_axi_rresp<=rb_rd_error ? SLVERR : OKAY;
                end
            end
            if(s_axi_rvalid && s_axi_rready) s_axi_rvalid<=0;
            if(rb_fifo_clear) begin overflow_sticky<=0; underflow_sticky<=0; end
        end
    end
endmodule
`default_nettype wire
