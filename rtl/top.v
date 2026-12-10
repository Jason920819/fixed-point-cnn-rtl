module top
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
    input srst_n,
    input enable,
    output valid,
    
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a3,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b3,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c3,
    input [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_weight,
    input [BIAS_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_bias, 
    
    output [6-1:0] sram_addr_a0_reg,
    output [6-1:0] sram_addr_a1_reg,
    output [6-1:0] sram_addr_a2_reg,
    output [6-1:0] sram_addr_a3_reg,
    output [6-1:0] sram_addr_b0_reg,
    output [6-1:0] sram_addr_b1_reg,
    output [6-1:0] sram_addr_b2_reg,
    output [6-1:0] sram_addr_b3_reg,
    output [6-1:0] sram_addr_c0_reg,
    output [6-1:0] sram_addr_c1_reg,
    output [6-1:0] sram_addr_c2_reg,
    output [6-1:0] sram_addr_c3_reg,
    output [9-1:0] sram_raddr_weight_reg,
    output [6-1:0] sram_raddr_bias_reg,
    
    output sram_wen_a0_reg,
    output sram_wen_a1_reg,
    output sram_wen_a2_reg,
    output sram_wen_a3_reg,
    output sram_wen_b0_reg,
    output sram_wen_b1_reg,
    output sram_wen_b2_reg,
    output sram_wen_b3_reg,
    output sram_wen_c0_reg,
    output sram_wen_c1_reg,
    output sram_wen_c2_reg,
    output sram_wen_c3_reg,
        
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2_reg,  
    output [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3_reg,  
        
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2_reg,
    output [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3_reg
  
);

    // enable_reg, use this for enable
    wire enable_reg;
    
    // rdata_reg, use this for data
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a0_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a1_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a2_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a3_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b0_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b1_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b2_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b3_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c0_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c1_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c2_reg;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c3_reg;
    wire [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_weight_reg;
    wire [BIAS_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_bias_reg;

    // sram_addr, use this for addr calculate
    wire [6-1:0] sram_addr_a0;
    wire [6-1:0] sram_addr_a1;
    wire [6-1:0] sram_addr_a2;
    wire [6-1:0] sram_addr_a3;
    wire [6-1:0] sram_addr_b0;
    wire [6-1:0] sram_addr_b1;
    wire [6-1:0] sram_addr_b2;
    wire [6-1:0] sram_addr_b3;
    wire [6-1:0] sram_addr_c0;
    wire [6-1:0] sram_addr_c1;
    wire [6-1:0] sram_addr_c2;
    wire [6-1:0] sram_addr_c3;
    wire [9-1:0] sram_raddr_weight;
    wire [6-1:0] sram_raddr_bias;

    // sram_wen, use this for wen
    wire sram_wen_a0;
    wire sram_wen_a1;
    wire sram_wen_a2;
    wire sram_wen_a3;
    wire sram_wen_b0;
    wire sram_wen_b1;
    wire sram_wen_b2;
    wire sram_wen_b3;
    wire sram_wen_c0;
    wire sram_wen_c1;
    wire sram_wen_c2;
    wire sram_wen_c3;

    // sram_wordmask, use this for wordmask
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2; 
    wire [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3;

    // sram_wdata, use this for wdata
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2;
    wire [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3;

    wire [2:0] state; // FSM state
    wire [5:0] page_cnt; // page_cnt when conv
    wire [2:0] time_cnt; // time_cnt when conv
    wire [3:0] channel_cnt; // channel_cnt when conv
    wire [5:0] final_cnt;

    wire signed [BW_PER_ACT-1:0] sram_b_out_data0;
    wire signed [BW_PER_ACT-1:0] sram_b_out_data1;
    wire signed [BW_PER_ACT-1:0] sram_b_out_data2;
    wire signed [BW_PER_ACT-1:0] sram_b_out_data3;

    wire [23:0] result0, result1, result2, result3, result4, result5, result6, result7, result8, result9; 

FSM FSM(
    .clk(clk),
    .srst_n(srst_n),
    .enable_reg(enable_reg),
    .state(state),
    .page_cnt(page_cnt),
    .time_cnt(time_cnt),
    .channel_cnt(channel_cnt),
    .final_cnt(final_cnt),
    .valid(valid)
);

calculate_unit calculate_unit(
    .clk(clk),
    .state(state),
    .page_cnt(page_cnt), // indicate how address locate
    .channel_cnt(channel_cnt), // indicate how weight locate
    .time_cnt(time_cnt),
    .final_cnt(final_cnt),

    .sram_rdata_a0_reg(sram_rdata_a0_reg),
    .sram_rdata_a1_reg(sram_rdata_a1_reg),
    .sram_rdata_a2_reg(sram_rdata_a2_reg),
    .sram_rdata_a3_reg(sram_rdata_a3_reg),
    .sram_rdata_b0_reg(sram_rdata_b0_reg),
    .sram_rdata_b1_reg(sram_rdata_b1_reg),
    .sram_rdata_b2_reg(sram_rdata_b2_reg),
    .sram_rdata_b3_reg(sram_rdata_b3_reg),
    .sram_rdata_c0_reg(sram_rdata_c0_reg),
    .sram_rdata_c1_reg(sram_rdata_c1_reg),
    .sram_rdata_c2_reg(sram_rdata_c2_reg),
    .sram_rdata_c3_reg(sram_rdata_c3_reg),

    .sram_b_out_data0(sram_b_out_data0),
    .sram_b_out_data1(sram_b_out_data1),
    .sram_b_out_data2(sram_b_out_data2),
    .sram_b_out_data3(sram_b_out_data3),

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

sram_ctrl sram_ctrl(
    .clk(clk),
    .state(state),
    .page_cnt(page_cnt),
    .time_cnt(time_cnt),
    .channel_cnt(channel_cnt),
    .final_cnt(final_cnt),

    .sram_rdata_weight_reg(sram_rdata_weight_reg),
    .sram_rdata_bias_reg(sram_rdata_bias_reg),

    .sram_b_out_data0(sram_b_out_data0),
    .sram_b_out_data1(sram_b_out_data1),
    .sram_b_out_data2(sram_b_out_data2),
    .sram_b_out_data3(sram_b_out_data3),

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

    .sram_addr_a0(sram_addr_a0),
    .sram_addr_a1(sram_addr_a1),
    .sram_addr_a2(sram_addr_a2),
    .sram_addr_a3(sram_addr_a3),
    .sram_addr_b0(sram_addr_b0),
    .sram_addr_b1(sram_addr_b1),
    .sram_addr_b2(sram_addr_b2),
    .sram_addr_b3(sram_addr_b3),
    .sram_addr_c0(sram_addr_c0),
    .sram_addr_c1(sram_addr_c1),
    .sram_addr_c2(sram_addr_c2),
    .sram_addr_c3(sram_addr_c3),
    .sram_raddr_weight(sram_raddr_weight),
    .sram_raddr_bias(sram_raddr_bias),

    .sram_wen_a0(sram_wen_a0),
    .sram_wen_a1(sram_wen_a1),
    .sram_wen_a2(sram_wen_a2),
    .sram_wen_a3(sram_wen_a3),
    .sram_wen_b0(sram_wen_b0),
    .sram_wen_b1(sram_wen_b1),
    .sram_wen_b2(sram_wen_b2),
    .sram_wen_b3(sram_wen_b3),
    .sram_wen_c0(sram_wen_c0),
    .sram_wen_c1(sram_wen_c1),
    .sram_wen_c2(sram_wen_c2),
    .sram_wen_c3(sram_wen_c3),

    .sram_wordmask_a0(sram_wordmask_a0), 
    .sram_wordmask_a1(sram_wordmask_a1), 
    .sram_wordmask_a2(sram_wordmask_a2), 
    .sram_wordmask_a3(sram_wordmask_a3), 
    .sram_wordmask_b0(sram_wordmask_b0), 
    .sram_wordmask_b1(sram_wordmask_b1), 
    .sram_wordmask_b2(sram_wordmask_b2), 
    .sram_wordmask_b3(sram_wordmask_b3), 
    .sram_wordmask_c0(sram_wordmask_c0), 
    .sram_wordmask_c1(sram_wordmask_c1), 
    .sram_wordmask_c2(sram_wordmask_c2), 
    .sram_wordmask_c3(sram_wordmask_c3),

    .sram_wdata_a0(sram_wdata_a0),
    .sram_wdata_a1(sram_wdata_a1),
    .sram_wdata_a2(sram_wdata_a2),
    .sram_wdata_a3(sram_wdata_a3),
    .sram_wdata_b0(sram_wdata_b0),
    .sram_wdata_b1(sram_wdata_b1),
    .sram_wdata_b2(sram_wdata_b2),
    .sram_wdata_b3(sram_wdata_b3),
    .sram_wdata_c0(sram_wdata_c0),
    .sram_wdata_c1(sram_wdata_c1),
    .sram_wdata_c2(sram_wdata_c2),
    .sram_wdata_c3(sram_wdata_c3)
);

IO_reg IO_reg(
    .clk(clk),
    
    .enable(enable),
    .enable_reg(enable_reg),

    .sram_rdata_a0(sram_rdata_a0),
    .sram_rdata_a1(sram_rdata_a1),
    .sram_rdata_a2(sram_rdata_a2),
    .sram_rdata_a3(sram_rdata_a3),
    .sram_rdata_b0(sram_rdata_b0),
    .sram_rdata_b1(sram_rdata_b1),
    .sram_rdata_b2(sram_rdata_b2),
    .sram_rdata_b3(sram_rdata_b3),
    .sram_rdata_c0(sram_rdata_c0),
    .sram_rdata_c1(sram_rdata_c1),
    .sram_rdata_c2(sram_rdata_c2),
    .sram_rdata_c3(sram_rdata_c3),
    .sram_rdata_weight(sram_rdata_weight),
    .sram_rdata_bias(sram_rdata_bias), 
    .sram_rdata_a0_reg(sram_rdata_a0_reg),
    .sram_rdata_a1_reg(sram_rdata_a1_reg),
    .sram_rdata_a2_reg(sram_rdata_a2_reg),
    .sram_rdata_a3_reg(sram_rdata_a3_reg),
    .sram_rdata_b0_reg(sram_rdata_b0_reg),
    .sram_rdata_b1_reg(sram_rdata_b1_reg),
    .sram_rdata_b2_reg(sram_rdata_b2_reg),
    .sram_rdata_b3_reg(sram_rdata_b3_reg),
    .sram_rdata_c0_reg(sram_rdata_c0_reg),
    .sram_rdata_c1_reg(sram_rdata_c1_reg),
    .sram_rdata_c2_reg(sram_rdata_c2_reg),
    .sram_rdata_c3_reg(sram_rdata_c3_reg),
    .sram_rdata_weight_reg(sram_rdata_weight_reg),
    .sram_rdata_bias_reg(sram_rdata_bias_reg), 
    

    .sram_addr_a0(sram_addr_a0),
    .sram_addr_a1(sram_addr_a1),
    .sram_addr_a2(sram_addr_a2),
    .sram_addr_a3(sram_addr_a3),
    .sram_addr_b0(sram_addr_b0),
    .sram_addr_b1(sram_addr_b1),
    .sram_addr_b2(sram_addr_b2),
    .sram_addr_b3(sram_addr_b3),
    .sram_addr_c0(sram_addr_c0),
    .sram_addr_c1(sram_addr_c1),
    .sram_addr_c2(sram_addr_c2),
    .sram_addr_c3(sram_addr_c3),
    .sram_raddr_weight(sram_raddr_weight),
    .sram_raddr_bias(sram_raddr_bias),
    .sram_addr_a0_reg(sram_addr_a0_reg),
    .sram_addr_a1_reg(sram_addr_a1_reg),
    .sram_addr_a2_reg(sram_addr_a2_reg),
    .sram_addr_a3_reg(sram_addr_a3_reg),
    .sram_addr_b0_reg(sram_addr_b0_reg),
    .sram_addr_b1_reg(sram_addr_b1_reg),
    .sram_addr_b2_reg(sram_addr_b2_reg),
    .sram_addr_b3_reg(sram_addr_b3_reg),
    .sram_addr_c0_reg(sram_addr_c0_reg),
    .sram_addr_c1_reg(sram_addr_c1_reg),
    .sram_addr_c2_reg(sram_addr_c2_reg),
    .sram_addr_c3_reg(sram_addr_c3_reg),
    .sram_raddr_weight_reg(sram_raddr_weight_reg),
    .sram_raddr_bias_reg(sram_raddr_bias_reg),
    

    .sram_wen_a0(sram_wen_a0),
    .sram_wen_a1(sram_wen_a1),
    .sram_wen_a2(sram_wen_a2),
    .sram_wen_a3(sram_wen_a3),
    .sram_wen_b0(sram_wen_b0),
    .sram_wen_b1(sram_wen_b1),
    .sram_wen_b2(sram_wen_b2),
    .sram_wen_b3(sram_wen_b3),
    .sram_wen_c0(sram_wen_c0),
    .sram_wen_c1(sram_wen_c1),
    .sram_wen_c2(sram_wen_c2),
    .sram_wen_c3(sram_wen_c3),
    .sram_wen_a0_reg(sram_wen_a0_reg),
    .sram_wen_a1_reg(sram_wen_a1_reg),
    .sram_wen_a2_reg(sram_wen_a2_reg),
    .sram_wen_a3_reg(sram_wen_a3_reg),
    .sram_wen_b0_reg(sram_wen_b0_reg),
    .sram_wen_b1_reg(sram_wen_b1_reg),
    .sram_wen_b2_reg(sram_wen_b2_reg),
    .sram_wen_b3_reg(sram_wen_b3_reg),
    .sram_wen_c0_reg(sram_wen_c0_reg),
    .sram_wen_c1_reg(sram_wen_c1_reg),
    .sram_wen_c2_reg(sram_wen_c2_reg),
    .sram_wen_c3_reg(sram_wen_c3_reg),
      

    .sram_wordmask_a0(sram_wordmask_a0),  
    .sram_wordmask_a1(sram_wordmask_a1),  
    .sram_wordmask_a2(sram_wordmask_a2),  
    .sram_wordmask_a3(sram_wordmask_a3),  
    .sram_wordmask_b0(sram_wordmask_b0),  
    .sram_wordmask_b1(sram_wordmask_b1),  
    .sram_wordmask_b2(sram_wordmask_b2),  
    .sram_wordmask_b3(sram_wordmask_b3),  
    .sram_wordmask_c0(sram_wordmask_c0),  
    .sram_wordmask_c1(sram_wordmask_c1),  
    .sram_wordmask_c2(sram_wordmask_c2),  
    .sram_wordmask_c3(sram_wordmask_c3), 
    .sram_wordmask_a0_reg(sram_wordmask_a0_reg),  
    .sram_wordmask_a1_reg(sram_wordmask_a1_reg),  
    .sram_wordmask_a2_reg(sram_wordmask_a2_reg),  
    .sram_wordmask_a3_reg(sram_wordmask_a3_reg),  
    .sram_wordmask_b0_reg(sram_wordmask_b0_reg),  
    .sram_wordmask_b1_reg(sram_wordmask_b1_reg),  
    .sram_wordmask_b2_reg(sram_wordmask_b2_reg),  
    .sram_wordmask_b3_reg(sram_wordmask_b3_reg),  
    .sram_wordmask_c0_reg(sram_wordmask_c0_reg),  
    .sram_wordmask_c1_reg(sram_wordmask_c1_reg),  
    .sram_wordmask_c2_reg(sram_wordmask_c2_reg),  
    .sram_wordmask_c3_reg(sram_wordmask_c3_reg),  
        

    .sram_wdata_a0(sram_wdata_a0),
    .sram_wdata_a1(sram_wdata_a1),
    .sram_wdata_a2(sram_wdata_a2),
    .sram_wdata_a3(sram_wdata_a3),
    .sram_wdata_b0(sram_wdata_b0),
    .sram_wdata_b1(sram_wdata_b1),
    .sram_wdata_b2(sram_wdata_b2),
    .sram_wdata_b3(sram_wdata_b3),
    .sram_wdata_c0(sram_wdata_c0),
    .sram_wdata_c1(sram_wdata_c1),
    .sram_wdata_c2(sram_wdata_c2),
    .sram_wdata_c3(sram_wdata_c3),
    .sram_wdata_a0_reg(sram_wdata_a0_reg),
    .sram_wdata_a1_reg(sram_wdata_a1_reg),
    .sram_wdata_a2_reg(sram_wdata_a2_reg),
    .sram_wdata_a3_reg(sram_wdata_a3_reg),
    .sram_wdata_b0_reg(sram_wdata_b0_reg),
    .sram_wdata_b1_reg(sram_wdata_b1_reg),
    .sram_wdata_b2_reg(sram_wdata_b2_reg),
    .sram_wdata_b3_reg(sram_wdata_b3_reg),
    .sram_wdata_c0_reg(sram_wdata_c0_reg),
    .sram_wdata_c1_reg(sram_wdata_c1_reg),
    .sram_wdata_c2_reg(sram_wdata_c2_reg),
    .sram_wdata_c3_reg(sram_wdata_c3_reg)
);

endmodule