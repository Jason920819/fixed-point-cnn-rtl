module kernel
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
    input signed [BW_PER_ACT-1:0] data0,
    input signed [BW_PER_ACT-1:0] data1,
    input signed [BW_PER_ACT-1:0] data2,
    input signed [BW_PER_ACT-1:0] data3,
    input signed [BW_PER_ACT-1:0] data4,
    input signed [BW_PER_ACT-1:0] data5,
    input signed [BW_PER_ACT-1:0] data6,
    input signed [BW_PER_ACT-1:0] data7,
    input signed [BW_PER_ACT-1:0] data8,

    input signed [BW_PER_PARAM-1:0] weight0,
    input signed [BW_PER_PARAM-1:0] weight1,
    input signed [BW_PER_PARAM-1:0] weight2,
    input signed [BW_PER_PARAM-1:0] weight3,
    input signed [BW_PER_PARAM-1:0] weight4,
    input signed [BW_PER_PARAM-1:0] weight5,
    input signed [BW_PER_PARAM-1:0] weight6,
    input signed [BW_PER_PARAM-1:0] weight7,
    input signed [BW_PER_PARAM-1:0] weight8,

    output reg signed [20:0] kernel_out0,
    output reg signed [20:0] kernel_out1,
    output reg signed [20:0] kernel_out2
);  
    // second DFF in conv1
    always @(posedge clk) begin
        kernel_out0 <= data0*weight0 + data1*weight1 + data2*weight2;
        kernel_out1 <= data3*weight3 + data4*weight4 + data5*weight5;
        kernel_out2 <= data6*weight6 + data7*weight7 + data8*weight8;
    end

endmodule