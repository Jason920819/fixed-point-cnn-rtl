module sram_ctrl_c
#(
    parameter CH_NUM = 4,
    parameter ACT_PER_ADDR = 4,
    parameter BW_PER_ACT = 12,
    parameter WEIGHT_PER_ADDR = 9,
    parameter BIAS_PER_ADDR = 1,
    parameter BW_PER_PARAM = 8
) 
(
    input [2:0] state,
    input [5:0] page_cnt,
    input [3:0] channel_cnt,
    input [2:0] time_cnt,
    input [5:0] final_cnt,

    input [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_weight_reg,
    input [BIAS_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_bias_reg,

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

    output reg [6-1:0] sram_addr_c0,
    output reg [6-1:0] sram_addr_c1,
    output reg [6-1:0] sram_addr_c2,
    output reg [6-1:0] sram_addr_c3,

    output reg sram_wen_c0,
    output reg sram_wen_c1,
    output reg sram_wen_c2,
    output reg sram_wen_c3,

    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3, 

    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3
);
    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    //sram_addr_c0, sram_wen_c, sram_wordmask_c, sram_wdata_c
    always @* begin
        sram_addr_c0 = 0;
        sram_addr_c1 = 0;
        sram_addr_c2 = 0;
        sram_addr_c3 = 0;
        sram_wen_c0 = 1;
        sram_wen_c1 = 1;
        sram_wen_c2 = 1;
        sram_wen_c3 = 1;
        sram_wordmask_c0 = {16{1'b1}};
        sram_wordmask_c1 = {16{1'b1}};
        sram_wordmask_c2 = {16{1'b1}};
        sram_wordmask_c3 = {16{1'b1}};
        sram_wdata_c0 = 0;
        sram_wdata_c1 = 0;
        sram_wdata_c2 = 0;
        sram_wdata_c3 = 0;
        case(state)
            LOAD:begin
                case(page_cnt)
                    2:begin 
                        sram_addr_c0 = 0;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                        sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                    end
                    3:begin
                        sram_addr_c1 = 0;
                        sram_wen_c1 = 0;
                        sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                        sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                    end
                    4:begin
                        sram_addr_c0 = 0;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                        sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                    end
                    5:begin
                        sram_addr_c1 = 0;
                        sram_wen_c1 = 0;
                        sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                        sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                    end
                endcase
            end
            CONV1:begin
                case(page_cnt)
                    3:begin // save conv1 start
                        if(channel_cnt[0])begin
                            sram_addr_c0 = 0;
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 0;
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    4:begin
                        if(channel_cnt[0])begin
                            sram_addr_c1 = 0;
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 0;
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    5:begin
                        if(channel_cnt[0])begin
                            sram_addr_c0 = 0;
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c2 = 0;
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c2 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    6:begin
                        if(channel_cnt[0])begin
                            sram_addr_c1 = 0;
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c3 = 0;
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c3 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end // save conv1 finish
                    7:begin 
                        if(channel_cnt[0])begin
                            sram_addr_c0 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    8:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    9:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c2 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c2 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    10:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c3 = 5 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c3 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    11:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    12:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    13:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c2 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c2 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    14:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c3 = 6 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c3 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    15:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 7 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 7 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    16:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 7 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 7 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    17:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    18:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    19:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c2 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c2 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    20:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c3 = 8 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c3 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    21:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    22:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b1}}};
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    23:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c0 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c2 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c2 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    24:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c1 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end else begin
                            sram_addr_c3 = 9 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b1}}, {8{1'b0}}};
                            sram_wdata_c3 = {96'b0, 16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg};
                        end
                    end
                    25:begin
                         if(channel_cnt[0])begin
                            sram_addr_c0 = 10 + 6 * channel_cnt[3:1];
                            sram_wen_c0 = 0;
                            sram_wordmask_c0 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c0 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c2 = 10 + 6 * channel_cnt[3:1];
                            sram_wen_c2 = 0;
                            sram_wordmask_c2 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c2 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end
                    26:begin
                         if(channel_cnt[0])begin
                            sram_addr_c1 = 10 + 6 * channel_cnt[3:1];
                            sram_wen_c1 = 0;
                            sram_wordmask_c1 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c1 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end else begin
                            sram_addr_c3 = 10 + 6 * channel_cnt[3:1];
                            sram_wen_c3 = 0;
                            sram_wordmask_c3 = {{8{1'b0}}, {8{1'b0}}}; ////
                            sram_wdata_c3 = {16'b0, sram_rdata_bias_reg, sram_rdata_weight_reg, 96'b0};
                        end
                    end

                    35:begin
                        case(time_cnt)
                            3:begin
                                sram_addr_c0 = 5;
                                sram_addr_c1 = 5;
                                sram_addr_c2 = 5;
                                sram_addr_c3 = 5;
                            end
                            4:begin
                                sram_addr_c0 = 6;
                                sram_addr_c1 = 6;
                                sram_addr_c2 = 6;
                                sram_addr_c3 = 6;
                            end
                            5:begin
                                sram_addr_c0 = 7;
                                sram_addr_c1 = 7;
                                sram_addr_c2 = 7;
                                sram_addr_c3 = 7;
                            end
                        endcase
                    end
                endcase
            end
            CONV2_3:begin
                case(channel_cnt)
                    0:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 8;
                                    sram_addr_c1 = 8;
                                    sram_addr_c2 = 8;
                                    sram_addr_c3 = 8;
                                end else begin
                                    sram_addr_c0 = 5;
                                    sram_addr_c1 = 5;
                                    sram_addr_c2 = 5;
                                    sram_addr_c3 = 5;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 9;
                                    sram_addr_c1 = 9;
                                    sram_addr_c2 = 9;
                                    sram_addr_c3 = 9;
                                end else begin
                                    sram_addr_c0 = 6;
                                    sram_addr_c1 = 6;
                                    sram_addr_c2 = 6;
                                    sram_addr_c3 = 6;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 10;
                                    sram_addr_c1 = 10;
                                    sram_addr_c2 = 10;
                                    sram_addr_c3 = 10;
                                end else begin
                                    sram_addr_c0 = 7;
                                    sram_addr_c1 = 7;
                                    sram_addr_c2 = 7;
                                    sram_addr_c3 = 7;
                                end
                            end
                        endcase
                    end
                    1:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 11;
                                    sram_addr_c1 = 11;
                                    sram_addr_c2 = 11;
                                    sram_addr_c3 = 11;
                                end else begin
                                    sram_addr_c0 = 8;
                                    sram_addr_c1 = 8;
                                    sram_addr_c2 = 8;
                                    sram_addr_c3 = 8;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 12;
                                    sram_addr_c1 = 12;
                                    sram_addr_c2 = 12;
                                    sram_addr_c3 = 12;
                                end else begin
                                    sram_addr_c0 = 9;
                                    sram_addr_c1 = 9;
                                    sram_addr_c2 = 9;
                                    sram_addr_c3 = 9;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 13;
                                    sram_addr_c1 = 13;
                                    sram_addr_c2 = 13;
                                    sram_addr_c3 = 13;
                                end else begin
                                    sram_addr_c0 = 10;
                                    sram_addr_c1 = 10;
                                    sram_addr_c2 = 10;
                                    sram_addr_c3 = 10;
                                end
                            end
                        endcase
                    end
                    2:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 14;
                                    sram_addr_c1 = 14;
                                    sram_addr_c2 = 14;
                                    sram_addr_c3 = 14;
                                end else begin
                                    sram_addr_c0 = 11;
                                    sram_addr_c1 = 11;
                                    sram_addr_c2 = 11;
                                    sram_addr_c3 = 11;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 15;
                                    sram_addr_c1 = 15;
                                    sram_addr_c2 = 15;
                                    sram_addr_c3 = 15;
                                end else begin
                                    sram_addr_c0 = 12;
                                    sram_addr_c1 = 12;
                                    sram_addr_c2 = 12;
                                    sram_addr_c3 = 12;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 16;
                                    sram_addr_c1 = 16;
                                    sram_addr_c2 = 16;
                                    sram_addr_c3 = 16;
                                end else begin
                                    sram_addr_c0 = 13;
                                    sram_addr_c1 = 13;
                                    sram_addr_c2 = 13;
                                    sram_addr_c3 = 13;
                                end
                            end
                        endcase
                    end
                    3:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 17;
                                    sram_addr_c1 = 17;
                                    sram_addr_c2 = 17;
                                    sram_addr_c3 = 17;
                                end else begin
                                    sram_addr_c0 = 14;
                                    sram_addr_c1 = 14;
                                    sram_addr_c2 = 14;
                                    sram_addr_c3 = 14;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 18;
                                    sram_addr_c1 = 18;
                                    sram_addr_c2 = 18;
                                    sram_addr_c3 = 18;
                                end else begin
                                    sram_addr_c0 = 15;
                                    sram_addr_c1 = 15;
                                    sram_addr_c2 = 15;
                                    sram_addr_c3 = 15;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 19;
                                    sram_addr_c1 = 19;
                                    sram_addr_c2 = 19;
                                    sram_addr_c3 = 19;
                                end else begin
                                    sram_addr_c0 = 16;
                                    sram_addr_c1 = 16;
                                    sram_addr_c2 = 16;
                                    sram_addr_c3 = 16;
                                end
                            end
                        endcase
                    end
                    4:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 20;
                                    sram_addr_c1 = 20;
                                    sram_addr_c2 = 20;
                                    sram_addr_c3 = 20;
                                end else begin
                                    sram_addr_c0 = 17;
                                    sram_addr_c1 = 17;
                                    sram_addr_c2 = 17;
                                    sram_addr_c3 = 17;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 21;
                                    sram_addr_c1 = 21;
                                    sram_addr_c2 = 21;
                                    sram_addr_c3 = 21;
                                end else begin
                                    sram_addr_c0 = 18;
                                    sram_addr_c1 = 18;
                                    sram_addr_c2 = 18;
                                    sram_addr_c3 = 18;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 22;
                                    sram_addr_c1 = 22;
                                    sram_addr_c2 = 22;
                                    sram_addr_c3 = 22;
                                end else begin
                                    sram_addr_c0 = 19;
                                    sram_addr_c1 = 19;
                                    sram_addr_c2 = 19;
                                    sram_addr_c3 = 19;
                                end
                            end
                        endcase
                    end
                    5:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 23;
                                    sram_addr_c1 = 23;
                                    sram_addr_c2 = 23;
                                    sram_addr_c3 = 23;
                                end else begin
                                    sram_addr_c0 = 20;
                                    sram_addr_c1 = 20;
                                    sram_addr_c2 = 20;
                                    sram_addr_c3 = 20;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 24;
                                    sram_addr_c1 = 24;
                                    sram_addr_c2 = 24;
                                    sram_addr_c3 = 24;
                                end else begin
                                    sram_addr_c0 = 21;
                                    sram_addr_c1 = 21;
                                    sram_addr_c2 = 21;
                                    sram_addr_c3 = 21;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 25;
                                    sram_addr_c1 = 25;
                                    sram_addr_c2 = 25;
                                    sram_addr_c3 = 25;
                                end else begin
                                    sram_addr_c0 = 22;
                                    sram_addr_c1 = 22;
                                    sram_addr_c2 = 22;
                                    sram_addr_c3 = 22;
                                end
                            end
                        endcase
                    end
                    6:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 26;
                                    sram_addr_c1 = 26;
                                    sram_addr_c2 = 26;
                                    sram_addr_c3 = 26;
                                end else begin
                                    sram_addr_c0 = 23;
                                    sram_addr_c1 = 23;
                                    sram_addr_c2 = 23;
                                    sram_addr_c3 = 23;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 27;
                                    sram_addr_c1 = 27;
                                    sram_addr_c2 = 27;
                                    sram_addr_c3 = 27;
                                end else begin
                                    sram_addr_c0 = 24;
                                    sram_addr_c1 = 24;
                                    sram_addr_c2 = 24;
                                    sram_addr_c3 = 24;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 28;
                                    sram_addr_c1 = 28;
                                    sram_addr_c2 = 28;
                                    sram_addr_c3 = 28;
                                end else begin
                                    sram_addr_c0 = 25;
                                    sram_addr_c1 = 25;
                                    sram_addr_c2 = 25;
                                    sram_addr_c3 = 25;
                                end
                            end
                        endcase
                    end
                    7:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 29;
                                    sram_addr_c1 = 29;
                                    sram_addr_c2 = 29;
                                    sram_addr_c3 = 29;
                                end else begin
                                    sram_addr_c0 = 26;
                                    sram_addr_c1 = 26;
                                    sram_addr_c2 = 26;
                                    sram_addr_c3 = 26;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 30;
                                    sram_addr_c1 = 30;
                                    sram_addr_c2 = 30;
                                    sram_addr_c3 = 30;
                                end else begin
                                    sram_addr_c0 = 27;
                                    sram_addr_c1 = 27;
                                    sram_addr_c2 = 27;
                                    sram_addr_c3 = 27;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 31;
                                    sram_addr_c1 = 31;
                                    sram_addr_c2 = 31;
                                    sram_addr_c3 = 31;
                                end else begin
                                    sram_addr_c0 = 28;
                                    sram_addr_c1 = 28;
                                    sram_addr_c2 = 28;
                                    sram_addr_c3 = 28;
                                end
                            end
                        endcase
                    end
                    8:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 32;
                                    sram_addr_c1 = 32;
                                    sram_addr_c2 = 32;
                                    sram_addr_c3 = 32;
                                end else begin
                                    sram_addr_c0 = 29;
                                    sram_addr_c1 = 29;
                                    sram_addr_c2 = 29;
                                    sram_addr_c3 = 29;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 33;
                                    sram_addr_c1 = 33;
                                    sram_addr_c2 = 33;
                                    sram_addr_c3 = 33;
                                end else begin
                                    sram_addr_c0 = 30;
                                    sram_addr_c1 = 30;
                                    sram_addr_c2 = 30;
                                    sram_addr_c3 = 30;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 34;
                                    sram_addr_c1 = 34;
                                    sram_addr_c2 = 34;
                                    sram_addr_c3 = 34;
                                end else begin
                                    sram_addr_c0 = 31;
                                    sram_addr_c1 = 31;
                                    sram_addr_c2 = 31;
                                    sram_addr_c3 = 31;
                                end
                            end
                        endcase
                    end
                    9:begin
                        case(time_cnt)
                            0:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 5;
                                    sram_addr_c1 = 5;
                                    sram_addr_c2 = 5;
                                    sram_addr_c3 = 5;
                                end else begin
                                    sram_addr_c0 = 32;
                                    sram_addr_c1 = 32;
                                    sram_addr_c2 = 32;
                                    sram_addr_c3 = 32;
                                end
                            end
                            1:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 6;
                                    sram_addr_c1 = 6;
                                    sram_addr_c2 = 6;
                                    sram_addr_c3 = 6;
                                end else begin
                                    sram_addr_c0 = 33;
                                    sram_addr_c1 = 33;
                                    sram_addr_c2 = 33;
                                    sram_addr_c3 = 33;
                                end
                            end
                            2:begin
                                if(page_cnt == 24) begin
                                    sram_addr_c0 = 7;
                                    sram_addr_c1 = 7;
                                    sram_addr_c2 = 7;
                                    sram_addr_c3 = 7;
                                end else begin
                                    sram_addr_c0 = 34;
                                    sram_addr_c1 = 34;
                                    sram_addr_c2 = 34;
                                    sram_addr_c3 = 34;
                                end
                            end
                        endcase
                    end
                endcase
            end
            
            GAP_SOFTMAX:begin
                case(final_cnt)
                    49:begin
                        sram_addr_c0 = 0;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result0;
                    end
                    50:begin
                        sram_addr_c0 = 1;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result1;
                    end
                    51:begin
                        sram_addr_c0 = 2;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result2;
                    end
                    52:begin
                        sram_addr_c0 = 3;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result3;
                    end
                    53:begin
                        sram_addr_c0 = 4;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result4;
                    end
                    54:begin
                        sram_addr_c0 = 5;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result5;
                    end
                    55:begin
                        sram_addr_c0 = 6;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result6;
                    end
                    56:begin
                        sram_addr_c0 = 7;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result7;
                    end
                    57:begin
                        sram_addr_c0 = 8;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result8;
                    end
                    58:begin
                        sram_addr_c0 = 9;
                        sram_wen_c0 = 0;
                        sram_wordmask_c0 = 0;
                        sram_wdata_c0 = result9;
                    end
                endcase
            end
        endcase
    end

endmodule