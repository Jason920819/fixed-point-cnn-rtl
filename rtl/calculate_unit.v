module calculate_unit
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
    input [5:0] page_cnt, // indicate how address locate
    input [3:0] channel_cnt, // indicate how weight locate
    input [2:0] time_cnt,
    input [5:0] final_cnt,

    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a0_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a1_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a2_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a3_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b0_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b1_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b2_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b3_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c0_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c1_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c2_reg,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c3_reg,

    output reg [BW_PER_ACT-1:0] sram_b_out_data0,
    output reg [BW_PER_ACT-1:0] sram_b_out_data1,
    output reg [BW_PER_ACT-1:0] sram_b_out_data2,
    output reg [BW_PER_ACT-1:0] sram_b_out_data3,

    output [23:0] result0,
    output [23:0] result1,
    output [23:0] result2,
    output [23:0] result3,
    output [23:0] result4,
    output [23:0] result5,
    output [23:0] result6,
    output [23:0] result7,
    output [23:0] result8,
    output [23:0] result9
);

    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data0, in_data1, in_data2, in_data3;
    reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data0_reg, in_data1_reg, in_data2_reg, in_data3_reg;
    reg [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight0, weight1, weight2, weight3;
    reg [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight0_reg, weight1_reg, weight2_reg, weight3_reg;
    reg [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight0_conv3, weight1_conv3, weight2_conv3, weight3_conv3;
    reg [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight0_conv3_reg, weight1_conv3_reg, weight2_conv3_reg, weight3_conv3_reg;

    reg [BIAS_PER_ADDR*BW_PER_PARAM-1:0] bias, bias_reg;
    reg [BIAS_PER_ADDR*BW_PER_PARAM-1:0] bias_conv3, bias_conv3_reg;

    wire [BW_PER_ACT-1:0] out_data0, out_data1, out_data2, out_data3;
    wire [BW_PER_ACT-1:0] out_data0_reg, out_data1_reg, out_data2_reg, out_data3_reg;
    wire [BW_PER_ACT-1:0] maxpool_out;
    wire [BW_PER_ACT-1:0] out_data_conv3_reg;

    wire [BW_PER_ACT-1:0] residue_out_reg;

    wire [BW_PER_ACT-1:0] gap_out;
    
    // first DFF in conv1 
    always @(posedge clk) begin
        in_data0_reg <= in_data0;
        in_data1_reg <= in_data1;
        in_data2_reg <= in_data2;
        in_data3_reg <= in_data3;
    end
    always @* begin
        in_data0 = 0;
        in_data1 = 0;
        in_data2 = 0;
        in_data3 = 0;
        case(state)
            CONV1:begin
                case(page_cnt[1:0])
                    0:begin
                        in_data0 = sram_rdata_a0_reg;
                        in_data1 = sram_rdata_a1_reg;
                        in_data2 = sram_rdata_a2_reg;
                        in_data3 = sram_rdata_a3_reg;
                    end
                    1:begin
                        in_data0 = sram_rdata_a1_reg;
                        in_data1 = sram_rdata_a0_reg;
                        in_data2 = sram_rdata_a3_reg;
                        in_data3 = sram_rdata_a2_reg;
                    end
                    2:begin
                        in_data0 = sram_rdata_a2_reg;
                        in_data1 = sram_rdata_a3_reg;
                        in_data2 = sram_rdata_a0_reg;
                        in_data3 = sram_rdata_a1_reg;
                    end
                    3:begin
                        in_data0 = sram_rdata_a3_reg;
                        in_data1 = sram_rdata_a2_reg;
                        in_data2 = sram_rdata_a1_reg;
                        in_data3 = sram_rdata_a0_reg;
                    end
                endcase
            end
            CONV2_3:begin
                case(page_cnt)
                    0,2,4,10,12,14,20,22,24:begin
                        in_data0 = sram_rdata_b0_reg;
                        in_data1 = sram_rdata_b1_reg;
                        in_data2 = sram_rdata_b2_reg;
                        in_data3 = sram_rdata_b3_reg;
                    end
                    1,3,11,13,21,23:begin
                        in_data0 = sram_rdata_b1_reg;
                        in_data1 = sram_rdata_b0_reg;
                        in_data2 = sram_rdata_b3_reg;
                        in_data3 = sram_rdata_b2_reg;
                    end
                    5,7,9,15,17,19:begin
                        in_data0 = sram_rdata_b2_reg;
                        in_data1 = sram_rdata_b3_reg;
                        in_data2 = sram_rdata_b0_reg;
                        in_data3 = sram_rdata_b1_reg;
                    end
                    6,8,16,18:begin
                        in_data0 = sram_rdata_b3_reg;
                        in_data1 = sram_rdata_b2_reg;
                        in_data2 = sram_rdata_b1_reg;
                        in_data3 = sram_rdata_b0_reg;
                    end
                endcase
            end
        endcase
    end 

    always @(posedge clk) begin
        weight0_reg <= weight0;
        weight1_reg <= weight1;
        weight2_reg <= weight2;
        weight3_reg <= weight3;
        bias_reg <= bias;

        weight0_conv3_reg <= weight0_conv3;
        weight1_conv3_reg <= weight1_conv3;
        weight2_conv3_reg <= weight2_conv3;
        weight3_conv3_reg <= weight3_conv3;
        bias_conv3_reg <= bias_conv3;
    end
    always @* begin
        weight0 = 0;
        weight1 = 0; 
        weight2 = 0; 
        weight3 = 0;
        bias = 0;

        weight0_conv3 = 0;
        weight1_conv3 = 0; 
        weight2_conv3 = 0; 
        weight3_conv3 = 0;
        bias_conv3 = 0;
        case(state)
            CONV1:begin
                if(channel_cnt[0])begin
                    weight0 = sram_rdata_c2_reg[167:96];
                    weight1 = sram_rdata_c3_reg[167:96]; 
                    weight2 = sram_rdata_c2_reg[71:0]; 
                    weight3 = sram_rdata_c3_reg[71:0];
                    bias = sram_rdata_c2_reg[175:168];
                end else begin
                    weight0 = sram_rdata_c0_reg[167:96];
                    weight1 = sram_rdata_c1_reg[167:96]; 
                    weight2 = sram_rdata_c0_reg[71:0]; 
                    weight3 = sram_rdata_c1_reg[71:0];
                    bias = sram_rdata_c0_reg[175:168];
                end
            end
            CONV2_3:begin
                weight0 = sram_rdata_c2_reg[167:96];
                weight1 = sram_rdata_c3_reg[167:96]; 
                weight2 = sram_rdata_c2_reg[71:0]; 
                weight3 = sram_rdata_c3_reg[71:0];
                bias = sram_rdata_c2_reg[175:168];

                weight0_conv3 = sram_rdata_c0_reg[167:96];
                weight1_conv3 = sram_rdata_c1_reg[167:96]; 
                weight2_conv3 = sram_rdata_c0_reg[71:0]; 
                weight3_conv3 = sram_rdata_c1_reg[71:0];
                bias_conv3 = sram_rdata_c0_reg[175:168];
            end
        endcase
    end

    always @* begin
        sram_b_out_data0 = out_data0;
        sram_b_out_data1 = out_data1;
        sram_b_out_data2 = out_data2;
        sram_b_out_data3 = out_data3;
    end

    conv1_2 conv1_2 (
        .clk(clk),
        .state(state),
        .time_cnt(time_cnt),

        .in_data0(in_data0_reg),
        .in_data1(in_data1_reg),
        .in_data2(in_data2_reg),
        .in_data3(in_data3_reg),
        .weight0(weight0_reg),
        .weight1(weight1_reg),
        .weight2(weight2_reg),
        .weight3(weight3_reg),
        .bias_tmp(bias_reg),

        .out_data0(out_data0),
        .out_data1(out_data1),
        .out_data2(out_data2),
        .out_data3(out_data3), // for conv1

        .out_data0_reg(out_data0_reg),
        .out_data1_reg(out_data1_reg),
        .out_data2_reg(out_data2_reg),
        .out_data3_reg(out_data3_reg)
    );

    maxpool maxpool(
        .out_data0_reg(out_data0_reg),
        .out_data1_reg(out_data1_reg),
        .out_data2_reg(out_data2_reg),
        .out_data3_reg(out_data3_reg),

        .maxpool_out(maxpool_out)
    );

    conv3 conv3 (
        .clk(clk),
        .state(state),
        .time_cnt(time_cnt),

        .in_data0(in_data0_reg),
        .in_data1(in_data1_reg),
        .in_data2(in_data2_reg),
        .in_data3(in_data3_reg),
        .weight0(weight0_conv3_reg),
        .weight1(weight1_conv3_reg),
        .weight2(weight2_conv3_reg),
        .weight3(weight3_conv3_reg),
        .bias_tmp(bias_conv3_reg),

        .out_data_conv3_reg(out_data_conv3_reg)
    );

    residue residue(
        .clk(clk),
        .maxpool(maxpool_out),
        .conv3(out_data_conv3_reg),
        .residue_out_reg(residue_out_reg)
    );

    gap gap(
        .clk(clk),
        .state(state),
        .page_cnt(page_cnt),
        .channel_cnt(channel_cnt),
        .time_cnt(time_cnt),

        .residue_out_reg(residue_out_reg),
        .gap_out(gap_out),
        .ready(ready)
    );

    
    softmax softmax(
        .clk(clk),
        .state(state),
        .final_cnt(final_cnt),
        .gap_out(gap_out),
        .ready(ready),

        .result0(result0),
        .result1(result1),
        .result2(result2),
        .result3(result3),
        .result4(result4),
        .result5(result5),
        .result6(result6),
        .result7(result7),
        .result8(result8),
        .result9(result9)
    );
    

endmodule