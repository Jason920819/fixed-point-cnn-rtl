module sram_ctrl
#(
    parameter CH_NUM = 4,
    parameter ACT_PER_ADDR = 4,
    parameter BW_PER_ACT = 12,
    parameter WEIGHT_PER_ADDR = 9,
    parameter BIAS_PER_ADDR = 1,
    parameter BW_PER_PARAM = 8
) 
(   
    input clk,
    input [2:0] state,
    input [5:0] page_cnt,
    input [2:0] time_cnt,
    input [3:0] channel_cnt,
    input [5:0] final_cnt,

    input [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_weight_reg,
    input [BIAS_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_bias_reg,

    input [BW_PER_ACT-1:0] sram_b_out_data0,
    input [BW_PER_ACT-1:0] sram_b_out_data1,
    input [BW_PER_ACT-1:0] sram_b_out_data2,
    input [BW_PER_ACT-1:0] sram_b_out_data3,

    input [23:0] result0,
    input [23:0] result1,
    input [23:0] result2,
    input [23:0] result3,
    input [23:0] result4,
    input [23:0] result5,
    input [23:0] result6,
    input [23:0] result7,
    input [23:0] result8,
    input [23:0] result9,

    output [6-1:0] sram_addr_a0,
    output [6-1:0] sram_addr_a1,
    output [6-1:0] sram_addr_a2,
    output [6-1:0] sram_addr_a3,
    output [6-1:0] sram_addr_b0,
    output [6-1:0] sram_addr_b1,
    output [6-1:0] sram_addr_b2,
    output [6-1:0] sram_addr_b3,
    output [6-1:0] sram_addr_c0,
    output [6-1:0] sram_addr_c1,
    output [6-1:0] sram_addr_c2,
    output [6-1:0] sram_addr_c3,
    output reg [9-1:0] sram_raddr_weight,
    output reg [6-1:0] sram_raddr_bias,

    output sram_wen_a0,
    output sram_wen_a1,
    output sram_wen_a2,
    output sram_wen_a3,
    output sram_wen_b0,
    output sram_wen_b1,
    output sram_wen_b2,
    output sram_wen_b3,
    output sram_wen_c0,
    output sram_wen_c1,
    output sram_wen_c2,
    output sram_wen_c3,

    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2, 
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3,

    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3
);

sram_ctrl_a sram_ctrl_a(
    .state(state),
    .page_cnt(page_cnt),

    .sram_addr_a0(sram_addr_a0),
    .sram_addr_a1(sram_addr_a1),
    .sram_addr_a2(sram_addr_a2),
    .sram_addr_a3(sram_addr_a3),

    .sram_wen_a0(sram_wen_a0),
    .sram_wen_a1(sram_wen_a1),
    .sram_wen_a2(sram_wen_a2),
    .sram_wen_a3(sram_wen_a3),

    .sram_wordmask_a0(sram_wordmask_a0), 
    .sram_wordmask_a1(sram_wordmask_a1), 
    .sram_wordmask_a2(sram_wordmask_a2), 
    .sram_wordmask_a3(sram_wordmask_a3), 

    .sram_wdata_a0(sram_wdata_a0),
    .sram_wdata_a1(sram_wdata_a1),
    .sram_wdata_a2(sram_wdata_a2),
    .sram_wdata_a3(sram_wdata_a3)
);

sram_ctrl_b sram_ctrl_b(
    .clk(clk),
    .state(state),
    .page_cnt_tmp(page_cnt),
    .channel_cnt_tmp(channel_cnt),
    .time_cnt_tmp(time_cnt),

    .out_data0(sram_b_out_data0),
    .out_data1(sram_b_out_data1),
    .out_data2(sram_b_out_data2),
    .out_data3(sram_b_out_data3),

    .sram_addr_b0(sram_addr_b0),
    .sram_addr_b1(sram_addr_b1),
    .sram_addr_b2(sram_addr_b2),
    .sram_addr_b3(sram_addr_b3),

    .sram_wen_b0(sram_wen_b0),
    .sram_wen_b1(sram_wen_b1),
    .sram_wen_b2(sram_wen_b2),
    .sram_wen_b3(sram_wen_b3),

    .sram_wordmask_b0(sram_wordmask_b0), 
    .sram_wordmask_b1(sram_wordmask_b1), 
    .sram_wordmask_b2(sram_wordmask_b2), 
    .sram_wordmask_b3(sram_wordmask_b3), 

    .sram_wdata_b0(sram_wdata_b0),
    .sram_wdata_b1(sram_wdata_b1),
    .sram_wdata_b2(sram_wdata_b2),
    .sram_wdata_b3(sram_wdata_b3)
);

sram_ctrl_c sram_ctrl_c(
    .state(state),
    .page_cnt(page_cnt),
    .channel_cnt(channel_cnt),
    .time_cnt(time_cnt),
    .final_cnt(final_cnt),

    .sram_rdata_weight_reg(sram_rdata_weight_reg),
    .sram_rdata_bias_reg(sram_rdata_bias_reg),

    .result0(result0),
    .result1(result1),
    .result2(result2),
    .result3(result3),
    .result4(result4),
    .result5(result5),
    .result6(result6),
    .result7(result7),
    .result8(result8),
    .result9(result9),

    .sram_addr_c0(sram_addr_c0),
    .sram_addr_c1(sram_addr_c1),
    .sram_addr_c2(sram_addr_c2),
    .sram_addr_c3(sram_addr_c3),

    .sram_wen_c0(sram_wen_c0),
    .sram_wen_c1(sram_wen_c1),
    .sram_wen_c2(sram_wen_c2),
    .sram_wen_c3(sram_wen_c3),

    .sram_wordmask_c0(sram_wordmask_c0), 
    .sram_wordmask_c1(sram_wordmask_c1), 
    .sram_wordmask_c2(sram_wordmask_c2), 
    .sram_wordmask_c3(sram_wordmask_c3), 

    .sram_wdata_c0(sram_wdata_c0),
    .sram_wdata_c1(sram_wdata_c1),
    .sram_wdata_c2(sram_wdata_c2),
    .sram_wdata_c3(sram_wdata_c3)
);

    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    // sram_raddr_weight
    always @* begin
        sram_raddr_weight = 0;
        case(state)
            IDLE:begin // include enable active, but the same
                sram_raddr_weight = 0;
            end
            LOAD:begin 
                if(page_cnt == 8) begin
                    sram_raddr_weight = 4;
                end else begin
                    sram_raddr_weight = page_cnt + 1; 
                end
            end
            CONV1:begin
                if(page_cnt < 4) begin
                    sram_raddr_weight = 4 + {channel_cnt, page_cnt[1:0]}; 
                end else if (page_cnt < 24) begin
                    sram_raddr_weight = channel_cnt[0] * 100 + channel_cnt[3:1] * 20 + page_cnt + 36;
                end else begin
                    sram_raddr_weight = 9'b0;
                end
            end
            default:begin
                sram_raddr_weight = 0;
            end
        endcase
    end

    // sram_raddr_bias
    always @* begin
        sram_raddr_bias = 0;
        case(state)
            IDLE:begin // include enable active, but the same
                sram_raddr_bias = 0;
            end
            LOAD:begin 
                sram_raddr_bias = 0;
            end
            CONV1:begin
                if(page_cnt < 4) sram_raddr_bias = channel_cnt + 1;
                else if (page_cnt < 14) sram_raddr_bias = channel_cnt[0] * 10 + {channel_cnt[3:1],1'b0} + 10;
                else if (page_cnt < 24) sram_raddr_bias = channel_cnt[0] * 10 + {channel_cnt[3:1],1'b0} + 11;
                
            end
            default:begin
                sram_raddr_bias = 0;
            end
        endcase
    end
endmodule