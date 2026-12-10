module maxpool
#(
    parameter CH_NUM = 4,
    parameter ACT_PER_ADDR = 4,
    parameter BW_PER_ACT = 12,
    parameter WEIGHT_PER_ADDR = 9,
    parameter BIAS_PER_ADDR = 1,
    parameter BW_PER_PARAM = 8
)
(
    input [BW_PER_ACT-1:0] out_data0_reg,
    input [BW_PER_ACT-1:0] out_data1_reg,
    input [BW_PER_ACT-1:0] out_data2_reg,
    input [BW_PER_ACT-1:0] out_data3_reg,

    output [BW_PER_ACT-1:0] maxpool_out
);

    wire [BW_PER_ACT-1:0] max_tmp1;
    wire [BW_PER_ACT-1:0] max_tmp2;


    assign max_tmp1 = (out_data0_reg > out_data1_reg)?  out_data0_reg : out_data1_reg;
    assign max_tmp2 = (out_data2_reg > out_data3_reg)?  out_data2_reg : out_data3_reg;

    assign maxpool_out = (max_tmp1 > max_tmp2)? max_tmp1 : max_tmp2;

endmodule