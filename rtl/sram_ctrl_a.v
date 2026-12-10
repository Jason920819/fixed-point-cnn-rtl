module sram_ctrl_a 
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

    output reg [6-1:0] sram_addr_a0,
    output reg [6-1:0] sram_addr_a1,
    output reg [6-1:0] sram_addr_a2,
    output reg [6-1:0] sram_addr_a3,

    output wire sram_wen_a0,
    output wire sram_wen_a1,
    output wire sram_wen_a2,
    output wire sram_wen_a3,

    output wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0,
    output wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1,
    output wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2,
    output wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3,

    output wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0,
    output wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1,
    output wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2,
    output wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3
);

    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    // sram_addr_a
    always @* begin
        sram_addr_a0 = 0;
        sram_addr_a1 = 0;
        sram_addr_a2 = 0;
        sram_addr_a3 = 0;
        case(state)
            IDLE:begin 
                sram_addr_a0 = 41;
                sram_addr_a1 = 41;
                sram_addr_a2 = 41;
                sram_addr_a3 = 41;
            end
            LOAD:begin 
                case(page_cnt)
                    6:begin // 0 conv
                        sram_addr_a0 = 0;
                        sram_addr_a1 = 0;
                        sram_addr_a2 = 0;
                        sram_addr_a3 = 0;
                    end
                    7:begin // 1 conv 
                        sram_addr_a0 = 1;
                        sram_addr_a1 = 0;
                        sram_addr_a2 = 1;
                        sram_addr_a3 = 0;
                    end
                    8:begin // 2 conv
                        sram_addr_a0 = 4;
                        sram_addr_a1 = 4;
                        sram_addr_a2 = 0;
                        sram_addr_a3 = 0;
                    end
                    default:begin
                        sram_addr_a0 = 41;
                        sram_addr_a1 = 41;
                        sram_addr_a2 = 41;
                        sram_addr_a3 = 41;
                    end
                endcase
            end
            CONV1:begin
                case(page_cnt)
                    0:begin // 3 conv
                        sram_addr_a0 = 5;
                        sram_addr_a1 = 4;
                        sram_addr_a2 = 1;
                        sram_addr_a3 = 0;
                    end
                    1:begin // 4 conv
                        sram_addr_a0 = 1;
                        sram_addr_a1 = 1;
                        sram_addr_a2 = 1;
                        sram_addr_a3 = 1;
                    end
                    2:begin // 5 conv
                        sram_addr_a0 = 2;
                        sram_addr_a1 = 1;
                        sram_addr_a2 = 2;
                        sram_addr_a3 = 1;
                    end
                    3:begin // 6 conv
                        sram_addr_a0 = 5;
                        sram_addr_a1 = 5;
                        sram_addr_a2 = 1;
                        sram_addr_a3 = 1;
                    end
                    4:begin // 7 conv
                        sram_addr_a0 = 6;
                        sram_addr_a1 = 5;
                        sram_addr_a2 = 2;
                        sram_addr_a3 = 1;
                    end
                    5:begin // 8 conv
                        sram_addr_a0 = 2;
                        sram_addr_a1 = 2;
                        sram_addr_a2 = 2;
                        sram_addr_a3 = 2;
                    end
                    6:begin // 9 conv
                        sram_addr_a0 = 3;
                        sram_addr_a1 = 2;
                        sram_addr_a2 = 3;
                        sram_addr_a3 = 2;
                    end
                    7:begin // 10 conv
                        sram_addr_a0 = 6;
                        sram_addr_a1 = 6;
                        sram_addr_a2 = 2;
                        sram_addr_a3 = 2;
                    end
                    8:begin // 11 conv
                        sram_addr_a0 = 7;
                        sram_addr_a1 = 6;
                        sram_addr_a2 = 3;
                        sram_addr_a3 = 2;
                    end
                    9:begin // 12 conv
                        sram_addr_a0 = 4;
                        sram_addr_a1 = 4;
                        sram_addr_a2 = 4;
                        sram_addr_a3 = 4;
                    end
                    10:begin // 13 conv
                        sram_addr_a0 = 5;
                        sram_addr_a1 = 4;
                        sram_addr_a2 = 5;
                        sram_addr_a3 = 4;
                    end
                    11:begin // 14 conv
                        sram_addr_a0 = 8;
                        sram_addr_a1 = 8;
                        sram_addr_a2 = 4;
                        sram_addr_a3 = 4;
                    end
                    12:begin // 15 conv
                        sram_addr_a0 = 9;
                        sram_addr_a1 = 8;
                        sram_addr_a2 = 5;
                        sram_addr_a3 = 4;
                    end
                    13:begin // 16 conv
                        sram_addr_a0 = 5;
                        sram_addr_a1 = 5;
                        sram_addr_a2 = 5;
                        sram_addr_a3 = 5;
                    end
                    14:begin // 17 conv
                        sram_addr_a0 = 6;
                        sram_addr_a1 = 5;
                        sram_addr_a2 = 6;
                        sram_addr_a3 = 5;
                    end
                    15:begin // 18 conv
                        sram_addr_a0 = 9;
                        sram_addr_a1 = 9;
                        sram_addr_a2 = 5;
                        sram_addr_a3 = 5;
                    end
                    16:begin // 19 conv
                        sram_addr_a0 = 10;
                        sram_addr_a1 = 9;
                        sram_addr_a2 = 6;
                        sram_addr_a3 = 5;
                    end
                    17:begin // 20 conv
                        sram_addr_a0 = 6;
                        sram_addr_a1 = 6;
                        sram_addr_a2 = 6;
                        sram_addr_a3 = 6;
                    end
                    18:begin // 21 conv
                        sram_addr_a0 = 7;
                        sram_addr_a1 = 6;
                        sram_addr_a2 = 7;
                        sram_addr_a3 = 6;
                    end
                    19:begin // 22 conv
                        sram_addr_a0 = 10;
                        sram_addr_a1 = 10;
                        sram_addr_a2 = 6;
                        sram_addr_a3 = 6;
                    end
                    20:begin // 23 conv
                        sram_addr_a0 = 11;
                        sram_addr_a1 = 10;
                        sram_addr_a2 = 7;
                        sram_addr_a3 = 6;
                    end
                    21:begin // 24 conv
                        sram_addr_a0 = 8;
                        sram_addr_a1 = 8;
                        sram_addr_a2 = 8;
                        sram_addr_a3 = 8;
                    end
                    22:begin // 25 conv
                        sram_addr_a0 = 9;
                        sram_addr_a1 = 8;
                        sram_addr_a2 = 9;
                        sram_addr_a3 = 8;
                    end
                    23:begin // 26 conv
                        sram_addr_a0 = 12;
                        sram_addr_a1 = 12;
                        sram_addr_a2 = 8;
                        sram_addr_a3 = 8;
                    end
                    24:begin // 27 conv
                        sram_addr_a0 = 13;
                        sram_addr_a1 = 12;
                        sram_addr_a2 = 9;
                        sram_addr_a3 = 8;
                    end
                    25:begin // 28 conv
                        sram_addr_a0 = 9;
                        sram_addr_a1 = 9;
                        sram_addr_a2 = 9;
                        sram_addr_a3 = 9;
                    end
                    26:begin // 29 conv
                        sram_addr_a0 = 10;
                        sram_addr_a1 = 9;
                        sram_addr_a2 = 10;
                        sram_addr_a3 = 9;
                    end
                    27:begin // 30 conv
                        sram_addr_a0 = 13;
                        sram_addr_a1 = 13;
                        sram_addr_a2 = 9;
                        sram_addr_a3 = 9;
                    end
                    28:begin // 31 conv
                        sram_addr_a0 = 14;
                        sram_addr_a1 = 13;
                        sram_addr_a2 = 10;
                        sram_addr_a3 = 9;
                    end
                    29:begin // 32 conv
                        sram_addr_a0 = 10;
                        sram_addr_a1 = 10;
                        sram_addr_a2 = 10;
                        sram_addr_a3 = 10;
                    end
                    30:begin // 33 conv
                        sram_addr_a0 = 11;
                        sram_addr_a1 = 10;
                        sram_addr_a2 = 11;
                        sram_addr_a3 = 10;
                    end
                    31:begin // 34 conv
                        sram_addr_a0 = 14;
                        sram_addr_a1 = 14;
                        sram_addr_a2 = 10;
                        sram_addr_a3 = 10;
                    end
                    32:begin // 35 conv
                        sram_addr_a0 = 15;
                        sram_addr_a1 = 14;
                        sram_addr_a2 = 11;
                        sram_addr_a3 = 10;
                    end
                    33:begin // next 0 conv
                        sram_addr_a0 = 0;
                        sram_addr_a1 = 0;
                        sram_addr_a2 = 0;
                        sram_addr_a3 = 0;
                    end
                    34:begin // next 1 conv
                        sram_addr_a0 = 1;
                        sram_addr_a1 = 0;
                        sram_addr_a2 = 1;
                        sram_addr_a3 = 0;
                    end
                    35:begin // next 2 conv
                        sram_addr_a0 = 4;
                        sram_addr_a1 = 4;
                        sram_addr_a2 = 0;
                        sram_addr_a3 = 0;
                    end
                    default:begin
                        sram_addr_a0 = 6'b0;
                        sram_addr_a1 = 6'b0;
                        sram_addr_a2 = 6'b0;
                        sram_addr_a3 = 6'b0;
                    end
                endcase
            end
            default:begin
                sram_addr_a0 = 41;
                sram_addr_a1 = 41;
                sram_addr_a2 = 41;
                sram_addr_a3 = 41;
            end
        endcase
    end

    // Group A is read-only. Continuous assignments keep simulation and synthesis aligned.
    assign {sram_wen_a0, sram_wen_a1, sram_wen_a2, sram_wen_a3} = 4'b1111;
    assign sram_wordmask_a0 = {CH_NUM*ACT_PER_ADDR{1'b1}};
    assign sram_wordmask_a1 = {CH_NUM*ACT_PER_ADDR{1'b1}};
    assign sram_wordmask_a2 = {CH_NUM*ACT_PER_ADDR{1'b1}};
    assign sram_wordmask_a3 = {CH_NUM*ACT_PER_ADDR{1'b1}};
    assign sram_wdata_a0 = 0;
    assign sram_wdata_a1 = 0;
    assign sram_wdata_a2 = 0;
    assign sram_wdata_a3 = 0;
    
endmodule
