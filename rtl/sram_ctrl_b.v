module sram_ctrl_b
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
    input [5:0] page_cnt_tmp,
    input [3:0] channel_cnt_tmp,
    input [2:0] time_cnt_tmp,

    input [BW_PER_ACT-1:0] out_data0,
    input [BW_PER_ACT-1:0] out_data1,
    input [BW_PER_ACT-1:0] out_data2,
    input [BW_PER_ACT-1:0] out_data3,

    output reg [6-1:0] sram_addr_b0,
    output reg [6-1:0] sram_addr_b1,
    output reg [6-1:0] sram_addr_b2,
    output reg [6-1:0] sram_addr_b3,

    output reg sram_wen_b0,
    output reg sram_wen_b1,
    output reg sram_wen_b2,
    output reg sram_wen_b3,

    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3, 

    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3
    
);
    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    reg [5:0] page_cnt, page_cnt_tmp2;
    reg [3:0] channel_cnt, channel_cnt_tmp2;
    reg [2:0] time_cnt, time_cnt_tmp2;

    always @(posedge clk) begin // the local cnt, delay 2 cycle
        page_cnt_tmp2 <= page_cnt_tmp;
        channel_cnt_tmp2 <= channel_cnt_tmp;
        time_cnt_tmp2 <= time_cnt_tmp;

        page_cnt <= page_cnt_tmp2;
        channel_cnt <= channel_cnt_tmp2;
        time_cnt <= time_cnt_tmp2;
    end

    //sram_addr_b, sram_wen_b, sram_wordmask_b, sram_wdata_b
    always @* begin
        sram_addr_b0 = 0;
        sram_addr_b1 = 0;
        sram_addr_b2 = 0;
        sram_addr_b3 = 0;
        sram_wen_b0 = 1;
        sram_wen_b1 = 1;
        sram_wen_b2 = 1;
        sram_wen_b3 = 1;
        sram_wordmask_b0 = {16{1'b1}};
        sram_wordmask_b1 = {16{1'b1}};
        sram_wordmask_b2 = {16{1'b1}};
        sram_wordmask_b3 = {16{1'b1}};
        sram_wdata_b0 = 0;
        sram_wdata_b1 = 0;
        sram_wdata_b2 = 0;
        sram_wdata_b3 = 0;

        case(state)
            CONV1:begin 
                // time_cnt_tmp for adjust timing, if adding stage, plz check
                if(time_cnt_tmp == 3) begin
                    sram_addr_b0 = 0;
                    sram_addr_b1 = 0;
                    sram_addr_b2 = 0;
                    sram_addr_b3 = 0;
                end else if (time_cnt_tmp == 4) begin
                    sram_addr_b0 = 9;
                    sram_addr_b1 = 9;
                    sram_addr_b2 = 9;
                    sram_addr_b3 = 9;
                end else if (time_cnt_tmp == 5) begin
                    sram_addr_b0 = 18;
                    sram_addr_b1 = 18;
                    sram_addr_b2 = 18;
                    sram_addr_b3 = 18;
                end else begin
                    sram_addr_b0 = page_cnt[5:2] + channel_cnt[3:2] * 9;
                    sram_addr_b1 = page_cnt[5:2] + channel_cnt[3:2] * 9;
                    sram_addr_b2 = page_cnt[5:2] + channel_cnt[3:2] * 9;
                    sram_addr_b3 = page_cnt[5:2] + channel_cnt[3:2] * 9;
                end

                if(time_cnt == 0) begin
                    case (page_cnt[1:0])
                        0: sram_wen_b0 = 0; 
                        1: sram_wen_b1 = 0;
                        2: sram_wen_b2 = 0;
                        3: sram_wen_b3 = 0; 
                    endcase
                end 

                if(time_cnt == 0) begin
                    case (channel_cnt[1:0])
                    0: begin
                        sram_wordmask_b0 = 16'h0000;
                        sram_wordmask_b1 = 16'h0000;
                        sram_wordmask_b2 = 16'h0000;
                        sram_wordmask_b3 = 16'h0000;
                    end
                    1: begin
                        sram_wordmask_b0 = 16'hf000;
                        sram_wordmask_b1 = 16'hf000;
                        sram_wordmask_b2 = 16'hf000;
                        sram_wordmask_b3 = 16'hf000;
                    end
                    2: begin
                        sram_wordmask_b0 = 16'hff00;
                        sram_wordmask_b1 = 16'hff00;
                        sram_wordmask_b2 = 16'hff00;
                        sram_wordmask_b3 = 16'hff00;  
                    end
                    3: begin
                        sram_wordmask_b0 = 16'hfff0;
                        sram_wordmask_b1 = 16'hfff0;
                        sram_wordmask_b2 = 16'hfff0;
                        sram_wordmask_b3 = 16'hfff0;
                    end
                    endcase
                end
                if(time_cnt == 0) begin
                    case (page_cnt[1:0])
                        0: begin
                        case (channel_cnt[1:0])
                            0: sram_wdata_b0 = {out_data0 , out_data1 , out_data2 , out_data3 , 144'b0}; 
                            1: sram_wdata_b0 = {48'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 96'b0};
                            2: sram_wdata_b0 = {96'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 48'b0};
                            3: sram_wdata_b0 = {144'b0 , out_data0 , out_data1 , out_data2 , out_data3}; 
                        endcase
                        end  
                        1: begin
                        case (channel_cnt[1:0])
                            0: sram_wdata_b1 = {out_data0 , out_data1 , out_data2 , out_data3 , 144'b0}; 
                            1: sram_wdata_b1 = {48'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 96'b0};
                            2: sram_wdata_b1 = {96'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 48'b0};
                            3: sram_wdata_b1 = {144'b0 , out_data0 , out_data1 , out_data2 , out_data3}; 
                        endcase
                        end 
                        2: begin
                        case (channel_cnt[1:0])
                            0: sram_wdata_b2 = {out_data0 , out_data1 , out_data2 , out_data3 , 144'b0}; 
                            1: sram_wdata_b2 = {48'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 96'b0};
                            2: sram_wdata_b2 = {96'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 48'b0};
                            3: sram_wdata_b2 = {144'b0 , out_data0 , out_data1 , out_data2 , out_data3}; 
                        endcase
                        end 
                        3: begin
                        case (channel_cnt[1:0])
                            0: sram_wdata_b3 = {out_data0 , out_data1 , out_data2 , out_data3 , 144'b0}; 
                            1: sram_wdata_b3 = {48'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 96'b0};
                            2: sram_wdata_b3 = {96'b0 , out_data0 , out_data1 , out_data2 , out_data3 , 48'b0};
                            3: sram_wdata_b3 = {144'b0 , out_data0 , out_data1 , out_data2 , out_data3}; 
                        endcase
                        end  
                    endcase
                end
            end
            CONV2_3:begin // cnt_tmp for adjust timing, if adding stage, plz check
                case(page_cnt_tmp)
                    0:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 1;
                                sram_addr_b1 = 0;
                                sram_addr_b2 = 1;
                                sram_addr_b3 = 0;
                            end
                            1:begin
                                sram_addr_b0 = 10;
                                sram_addr_b1 = 9;
                                sram_addr_b2 = 10;
                                sram_addr_b3 = 9;
                            end
                            2:begin
                                sram_addr_b0 = 19;
                                sram_addr_b1 = 18;
                                sram_addr_b2 = 19;
                                sram_addr_b3 = 18;
                            end
                        endcase
                    end
                    1:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 1;
                                sram_addr_b1 = 1;
                                sram_addr_b2 = 1;
                                sram_addr_b3 = 1;
                            end
                            1:begin
                                sram_addr_b0 = 10;
                                sram_addr_b1 = 10;
                                sram_addr_b2 = 10;
                                sram_addr_b3 = 10;
                            end
                            2:begin
                                sram_addr_b0 = 19;
                                sram_addr_b1 = 19;
                                sram_addr_b2 = 19;
                                sram_addr_b3 = 19;
                            end
                        endcase
                    end
                    2:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 2;
                                sram_addr_b1 = 1;
                                sram_addr_b2 = 2;
                                sram_addr_b3 = 1;
                            end
                            1:begin
                                sram_addr_b0 = 11;
                                sram_addr_b1 = 10;
                                sram_addr_b2 = 11;
                                sram_addr_b3 = 10;
                            end
                            2:begin
                                sram_addr_b0 = 20;
                                sram_addr_b1 = 19;
                                sram_addr_b2 = 20;
                                sram_addr_b3 = 19;
                            end
                        endcase
                    end
                    3:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 2;
                                sram_addr_b1 = 2;
                                sram_addr_b2 = 2;
                                sram_addr_b3 = 2;
                            end
                            1:begin
                                sram_addr_b0 = 11;
                                sram_addr_b1 = 11;
                                sram_addr_b2 = 11;
                                sram_addr_b3 = 11;
                            end
                            2:begin
                                sram_addr_b0 = 20;
                                sram_addr_b1 = 20;
                                sram_addr_b2 = 20;
                                sram_addr_b3 = 20;
                            end
                        endcase
                    end
                    4:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 3;
                                sram_addr_b1 = 3;
                                sram_addr_b2 = 0;
                                sram_addr_b3 = 0;
                            end
                            1:begin
                                sram_addr_b0 = 12;
                                sram_addr_b1 = 12;
                                sram_addr_b2 = 9;
                                sram_addr_b3 = 9;
                            end
                            2:begin
                                sram_addr_b0 = 21;
                                sram_addr_b1 = 21;
                                sram_addr_b2 = 18;
                                sram_addr_b3 = 18;
                            end
                        endcase
                    end
                    5:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 4;
                                sram_addr_b1 = 3;
                                sram_addr_b2 = 1;
                                sram_addr_b3 = 0;
                            end
                            1:begin
                                sram_addr_b0 = 13;
                                sram_addr_b1 = 12;
                                sram_addr_b2 = 10;
                                sram_addr_b3 = 9;
                            end
                            2:begin
                                sram_addr_b0 = 22;
                                sram_addr_b1 = 21;
                                sram_addr_b2 = 19;
                                sram_addr_b3 = 18;
                            end
                        endcase
                    end
                    6:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 4;
                                sram_addr_b1 = 4;
                                sram_addr_b2 = 1;
                                sram_addr_b3 = 1;
                            end
                            1:begin
                                sram_addr_b0 = 13;
                                sram_addr_b1 = 13;
                                sram_addr_b2 = 10;
                                sram_addr_b3 = 10;
                            end
                            2:begin
                                sram_addr_b0 = 22;
                                sram_addr_b1 = 22;
                                sram_addr_b2 = 19;
                                sram_addr_b3 = 19;
                            end
                        endcase
                    end
                    7:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 5;
                                sram_addr_b1 = 4;
                                sram_addr_b2 = 2;
                                sram_addr_b3 = 1;
                            end
                            1:begin
                                sram_addr_b0 = 14;
                                sram_addr_b1 = 13;
                                sram_addr_b2 = 11;
                                sram_addr_b3 = 10;
                            end
                            2:begin
                                sram_addr_b0 = 23;
                                sram_addr_b1 = 22;
                                sram_addr_b2 = 20;
                                sram_addr_b3 = 19;
                            end
                        endcase
                    end
                    8:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 5;
                                sram_addr_b1 = 5;
                                sram_addr_b2 = 2;
                                sram_addr_b3 = 2;
                            end
                            1:begin
                                sram_addr_b0 = 14;
                                sram_addr_b1 = 14;
                                sram_addr_b2 = 11;
                                sram_addr_b3 = 11;
                            end
                            2:begin
                                sram_addr_b0 = 23;
                                sram_addr_b1 = 23;
                                sram_addr_b2 = 20;
                                sram_addr_b3 = 20;
                            end
                        endcase
                    end
                    9:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 3;
                                sram_addr_b1 = 3;
                                sram_addr_b2 = 3;
                                sram_addr_b3 = 3;
                            end
                            1:begin
                                sram_addr_b0 = 12;
                                sram_addr_b1 = 12;
                                sram_addr_b2 = 12;
                                sram_addr_b3 = 12;
                            end
                            2:begin
                                sram_addr_b0 = 21;
                                sram_addr_b1 = 21;
                                sram_addr_b2 = 21;
                                sram_addr_b3 = 21;
                            end
                        endcase
                    end
                    10:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 4;
                                sram_addr_b1 = 3;
                                sram_addr_b2 = 4;
                                sram_addr_b3 = 3;
                            end
                            1:begin
                                sram_addr_b0 = 13;
                                sram_addr_b1 = 12;
                                sram_addr_b2 = 13;
                                sram_addr_b3 = 12;
                            end
                            2:begin
                                sram_addr_b0 = 22;
                                sram_addr_b1 = 21;
                                sram_addr_b2 = 22;
                                sram_addr_b3 = 21;
                            end
                        endcase
                    end
                    11:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 4;
                                sram_addr_b1 = 4;
                                sram_addr_b2 = 4;
                                sram_addr_b3 = 4;
                            end
                            1:begin
                                sram_addr_b0 = 13;
                                sram_addr_b1 = 13;
                                sram_addr_b2 = 13;
                                sram_addr_b3 = 13;
                            end
                            2:begin
                                sram_addr_b0 = 22;
                                sram_addr_b1 = 22;
                                sram_addr_b2 = 22;
                                sram_addr_b3 = 22;
                            end
                        endcase
                    end
                    12:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 5;
                                sram_addr_b1 = 4;
                                sram_addr_b2 = 5;
                                sram_addr_b3 = 4;
                            end
                            1:begin
                                sram_addr_b0 = 14;
                                sram_addr_b1 = 13;
                                sram_addr_b2 = 14;
                                sram_addr_b3 = 13;
                            end
                            2:begin
                                sram_addr_b0 = 23;
                                sram_addr_b1 = 22;
                                sram_addr_b2 = 23;
                                sram_addr_b3 = 22;
                            end
                        endcase
                    end
                    13:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 5;
                                sram_addr_b1 = 5;
                                sram_addr_b2 = 5;
                                sram_addr_b3 = 5;
                            end
                            1:begin
                                sram_addr_b0 = 14;
                                sram_addr_b1 = 14;
                                sram_addr_b2 = 14;
                                sram_addr_b3 = 14;
                            end
                            2:begin
                                sram_addr_b0 = 23;
                                sram_addr_b1 = 23;
                                sram_addr_b2 = 23;
                                sram_addr_b3 = 23;
                            end
                        endcase
                    end
                    14:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 6;
                                sram_addr_b1 = 6;
                                sram_addr_b2 = 3;
                                sram_addr_b3 = 3;
                            end
                            1:begin
                                sram_addr_b0 = 15;
                                sram_addr_b1 = 15;
                                sram_addr_b2 = 12;
                                sram_addr_b3 = 12;
                            end
                            2:begin
                                sram_addr_b0 = 24;
                                sram_addr_b1 = 24;
                                sram_addr_b2 = 21;
                                sram_addr_b3 = 21;
                            end
                        endcase
                    end
                    15:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 7;
                                sram_addr_b1 = 6;
                                sram_addr_b2 = 4;
                                sram_addr_b3 = 3;
                            end
                            1:begin
                                sram_addr_b0 = 16;
                                sram_addr_b1 = 15;
                                sram_addr_b2 = 13;
                                sram_addr_b3 = 12;
                            end
                            2:begin
                                sram_addr_b0 = 25;
                                sram_addr_b1 = 24;
                                sram_addr_b2 = 22;
                                sram_addr_b3 = 21;
                            end
                        endcase
                    end
                    16:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 7;
                                sram_addr_b1 = 7;
                                sram_addr_b2 = 4;
                                sram_addr_b3 = 4;
                            end
                            1:begin
                                sram_addr_b0 = 16;
                                sram_addr_b1 = 16;
                                sram_addr_b2 = 13;
                                sram_addr_b3 = 13;
                            end
                            2:begin
                                sram_addr_b0 = 25;
                                sram_addr_b1 = 25;
                                sram_addr_b2 = 22;
                                sram_addr_b3 = 22;
                            end
                        endcase
                    end
                    17:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 8;
                                sram_addr_b1 = 7;
                                sram_addr_b2 = 5;
                                sram_addr_b3 = 4;
                            end
                            1:begin
                                sram_addr_b0 = 17;
                                sram_addr_b1 = 16;
                                sram_addr_b2 = 14;
                                sram_addr_b3 = 13;
                            end
                            2:begin
                                sram_addr_b0 = 26;
                                sram_addr_b1 = 25;
                                sram_addr_b2 = 23;
                                sram_addr_b3 = 22;
                            end
                        endcase
                    end
                    18:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 8;
                                sram_addr_b1 = 8;
                                sram_addr_b2 = 5;
                                sram_addr_b3 = 5;
                            end
                            1:begin
                                sram_addr_b0 = 17;
                                sram_addr_b1 = 17;
                                sram_addr_b2 = 14;
                                sram_addr_b3 = 14;
                            end
                            2:begin
                                sram_addr_b0 = 26;
                                sram_addr_b1 = 26;
                                sram_addr_b2 = 23;
                                sram_addr_b3 = 23;
                            end
                        endcase
                    end
                    19:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 6;
                                sram_addr_b1 = 6;
                                sram_addr_b2 = 6;
                                sram_addr_b3 = 6;
                            end
                            1:begin
                                sram_addr_b0 = 15;
                                sram_addr_b1 = 15;
                                sram_addr_b2 = 15;
                                sram_addr_b3 = 15;
                            end
                            2:begin
                                sram_addr_b0 = 24;
                                sram_addr_b1 = 24;
                                sram_addr_b2 = 24;
                                sram_addr_b3 = 24;
                            end
                        endcase
                    end
                    20:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 7;
                                sram_addr_b1 = 6;
                                sram_addr_b2 = 7;
                                sram_addr_b3 = 6;
                            end
                            1:begin
                                sram_addr_b0 = 16;
                                sram_addr_b1 = 15;
                                sram_addr_b2 = 16;
                                sram_addr_b3 = 15;
                            end
                            2:begin
                                sram_addr_b0 = 25;
                                sram_addr_b1 = 24;
                                sram_addr_b2 = 25;
                                sram_addr_b3 = 24;
                            end
                        endcase
                    end
                    21:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 7;
                                sram_addr_b1 = 7;
                                sram_addr_b2 = 7;
                                sram_addr_b3 = 7;
                            end
                            1:begin
                                sram_addr_b0 = 16;
                                sram_addr_b1 = 16;
                                sram_addr_b2 = 16;
                                sram_addr_b3 = 16;
                            end
                            2:begin
                                sram_addr_b0 = 25;
                                sram_addr_b1 = 25;
                                sram_addr_b2 = 25;
                                sram_addr_b3 = 25;
                            end
                        endcase
                    end
                    22:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 8;
                                sram_addr_b1 = 7;
                                sram_addr_b2 = 8;
                                sram_addr_b3 = 7;
                            end
                            1:begin
                                sram_addr_b0 = 17;
                                sram_addr_b1 = 16;
                                sram_addr_b2 = 17;
                                sram_addr_b3 = 16;
                            end
                            2:begin
                                sram_addr_b0 = 26;
                                sram_addr_b1 = 25;
                                sram_addr_b2 = 26;
                                sram_addr_b3 = 25;
                            end
                        endcase
                    end
                    23:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 8;
                                sram_addr_b1 = 8;
                                sram_addr_b2 = 8;
                                sram_addr_b3 = 8;
                            end
                            1:begin
                                sram_addr_b0 = 17;
                                sram_addr_b1 = 17;
                                sram_addr_b2 = 17;
                                sram_addr_b3 = 17;
                            end
                            2:begin
                                sram_addr_b0 = 26;
                                sram_addr_b1 = 26;
                                sram_addr_b2 = 26;
                                sram_addr_b3 = 26;
                            end
                        endcase
                    end
                    24:begin
                        case(time_cnt_tmp)
                            0:begin
                                sram_addr_b0 = 0;
                                sram_addr_b1 = 0;
                                sram_addr_b2 = 0;
                                sram_addr_b3 = 0;
                            end
                            1:begin
                                sram_addr_b0 = 9;
                                sram_addr_b1 = 9;
                                sram_addr_b2 = 9;
                                sram_addr_b3 = 9;
                            end
                            2:begin
                                sram_addr_b0 = 18;
                                sram_addr_b1 = 18;
                                sram_addr_b2 = 18;
                                sram_addr_b3 = 18;
                            end
                        endcase
                    end
                endcase
            end
        endcase

    end
endmodule