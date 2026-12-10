module conv3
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
    input [2:0] time_cnt,

    input signed [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data0,
    input signed [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data1,
    input signed [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data2,
    input signed [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] in_data3,
    input signed [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight0,
    input signed [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight1,
    input signed [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight2,
    input signed [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] weight3,
    input signed [BW_PER_PARAM-1:0] bias_tmp,

    output reg [BW_PER_ACT-1:0] out_data_conv3_reg
);  
    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    wire signed [20:0] out0_0_0, out0_0_1, out0_0_2;
    wire signed [20:0] out1_0_0, out1_0_1, out1_0_2;
    wire signed [20:0] out2_0_0, out2_0_1, out2_0_2;
    wire signed [20:0] out3_0_0, out3_0_1, out3_0_2;

    reg signed [23:0] out0_sum;
    reg signed [23:0] out0_round;
    reg signed [23:0] out0_quantized;

    reg signed [23:0] out0_buf;
    reg signed [23:0] nx_out0_buf;
    reg signed [BW_PER_PARAM-1:0] bias, bias_reg;

    reg [2:0] time_cnt_reg, time_cnt_reg2;

    reg signed [BW_PER_ACT-1:0] out_data_conv3;

    always @(posedge clk) begin // here for adjust timing, delay 1 cycle, and buf delay 1 cycle too
        time_cnt_reg <= time_cnt;
        time_cnt_reg2 <= time_cnt_reg;
    end

    always @(posedge clk) begin // second DFF in conv
        bias <= bias_tmp;
        bias_reg <= bias;
    end

    
    always @(posedge clk) begin
        out0_buf <= nx_out0_buf;
    end
    always @* begin
        out0_sum = (out0_0_0 + out0_0_1 + out0_0_2 + 
                    out1_0_0 + out1_0_1 + out1_0_2 + 
                    out2_0_0 + out2_0_1 + out2_0_2 + 
                    out3_0_0 + out3_0_1 + out3_0_2);          
        nx_out0_buf = 0;
        case(state)
            CONV2_3:begin
                case(time_cnt_reg2)
                    0:nx_out0_buf = out0_sum;
                    1:nx_out0_buf = out0_buf + out0_sum;
                    2:nx_out0_buf = out0_buf + out0_sum; //If doesn't add bias, then have to delay bias one more
                endcase
            end
            default:nx_out0_buf = 0;
        endcase
    end

    always @(posedge clk) begin
        out_data_conv3_reg <= out_data_conv3;
    end
    always @* begin
        out0_round = out0_buf + (bias_reg << 4) + 32;
        out0_quantized = out0_round >>> 6;
        case(time_cnt)
            2:begin
                if(out0_quantized > 2047) out_data_conv3 = 2047;
                else if (out0_quantized < 0) out_data_conv3 = 0;
                else out_data_conv3 = out0_quantized[11:0];
            end
            default:out_data_conv3 = 0;
        endcase
    end



    kernel kernel0(
        .clk(clk),
        .data0(in_data0[(191 - 48 * 0):(180 - 48 * 0)]),
        .data1(in_data0[(179 - 48 * 0):(168 - 48 * 0)]),
        .data2(in_data1[(191 - 48 * 0):(180 - 48 * 0)]),
        .data3(in_data0[(167 - 48 * 0):(156 - 48 * 0)]),
        .data4(in_data0[(155 - 48 * 0):(144 - 48 * 0)]),
        .data5(in_data1[(167 - 48 * 0):(156 - 48 * 0)]),
        .data6(in_data2[(191 - 48 * 0):(180 - 48 * 0)]),
        .data7(in_data2[(179 - 48 * 0):(168 - 48 * 0)]),
        .data8(in_data3[(191 - 48 * 0):(180 - 48 * 0)]),
        .weight0(weight0[71:64]),
        .weight1(weight0[63:56]),
        .weight2(weight0[55:48]),
        .weight3(weight0[47:40]),
        .weight4(weight0[39:32]),
        .weight5(weight0[31:24]),
        .weight6(weight0[23:16]),
        .weight7(weight0[15:8]),
        .weight8(weight0[7:0]),
        .kernel_out0(out0_0_0),
        .kernel_out1(out0_0_1),
        .kernel_out2(out0_0_2)
    );
    kernel kernel1(
        .clk(clk),
        .data0(in_data0[(191 - 48 * 1):(180 - 48 * 1)]),
        .data1(in_data0[(179 - 48 * 1):(168 - 48 * 1)]),
        .data2(in_data1[(191 - 48 * 1):(180 - 48 * 1)]),
        .data3(in_data0[(167 - 48 * 1):(156 - 48 * 1)]),
        .data4(in_data0[(155 - 48 * 1):(144 - 48 * 1)]),
        .data5(in_data1[(167 - 48 * 1):(156 - 48 * 1)]),
        .data6(in_data2[(191 - 48 * 1):(180 - 48 * 1)]),
        .data7(in_data2[(179 - 48 * 1):(168 - 48 * 1)]),
        .data8(in_data3[(191 - 48 * 1):(180 - 48 * 1)]),
        .weight0(weight1[71:64]),
        .weight1(weight1[63:56]),
        .weight2(weight1[55:48]),
        .weight3(weight1[47:40]),
        .weight4(weight1[39:32]),
        .weight5(weight1[31:24]),
        .weight6(weight1[23:16]),
        .weight7(weight1[15:8]),
        .weight8(weight1[7:0]),
        .kernel_out0(out1_0_0),
        .kernel_out1(out1_0_1),
        .kernel_out2(out1_0_2)
    );
    kernel kernel2(
        .clk(clk),
        .data0(in_data0[(191 - 48 * 2):(180 - 48 * 2)]),
        .data1(in_data0[(179 - 48 * 2):(168 - 48 * 2)]),
        .data2(in_data1[(191 - 48 * 2):(180 - 48 * 2)]),
        .data3(in_data0[(167 - 48 * 2):(156 - 48 * 2)]),
        .data4(in_data0[(155 - 48 * 2):(144 - 48 * 2)]),
        .data5(in_data1[(167 - 48 * 2):(156 - 48 * 2)]),
        .data6(in_data2[(191 - 48 * 2):(180 - 48 * 2)]),
        .data7(in_data2[(179 - 48 * 2):(168 - 48 * 2)]),
        .data8(in_data3[(191 - 48 * 2):(180 - 48 * 2)]),
        .weight0(weight2[71:64]),
        .weight1(weight2[63:56]),
        .weight2(weight2[55:48]),
        .weight3(weight2[47:40]),
        .weight4(weight2[39:32]),
        .weight5(weight2[31:24]),
        .weight6(weight2[23:16]),
        .weight7(weight2[15:8]),
        .weight8(weight2[7:0]),
        .kernel_out0(out2_0_0),
        .kernel_out1(out2_0_1),
        .kernel_out2(out2_0_2)
    );
    kernel kernel3(
        .clk(clk),
        .data0(in_data0[(191 - 48 * 3):(180 - 48 * 3)]),
        .data1(in_data0[(179 - 48 * 3):(168 - 48 * 3)]),
        .data2(in_data1[(191 - 48 * 3):(180 - 48 * 3)]),
        .data3(in_data0[(167 - 48 * 3):(156 - 48 * 3)]),
        .data4(in_data0[(155 - 48 * 3):(144 - 48 * 3)]),
        .data5(in_data1[(167 - 48 * 3):(156 - 48 * 3)]),
        .data6(in_data2[(191 - 48 * 3):(180 - 48 * 3)]),
        .data7(in_data2[(179 - 48 * 3):(168 - 48 * 3)]),
        .data8(in_data3[(191 - 48 * 3):(180 - 48 * 3)]),
        .weight0(weight3[71:64]),
        .weight1(weight3[63:56]),
        .weight2(weight3[55:48]),
        .weight3(weight3[47:40]),
        .weight4(weight3[39:32]),
        .weight5(weight3[31:24]),
        .weight6(weight3[23:16]),
        .weight7(weight3[15:8]),
        .weight8(weight3[7:0]),
        .kernel_out0(out3_0_0),
        .kernel_out1(out3_0_1),
        .kernel_out2(out3_0_2)
    );
endmodule