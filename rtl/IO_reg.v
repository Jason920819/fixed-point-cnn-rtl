module IO_reg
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

    input enable,
    output reg enable_reg,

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
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_a3_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_b3_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_rdata_c3_reg,
    output reg [WEIGHT_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_weight_reg,
    output reg [BIAS_PER_ADDR*BW_PER_PARAM-1:0] sram_rdata_bias_reg, 
    

    input [6-1:0] sram_addr_a0,
    input [6-1:0] sram_addr_a1,
    input [6-1:0] sram_addr_a2,
    input [6-1:0] sram_addr_a3,
    input [6-1:0] sram_addr_b0,
    input [6-1:0] sram_addr_b1,
    input [6-1:0] sram_addr_b2,
    input [6-1:0] sram_addr_b3,
    input [6-1:0] sram_addr_c0,
    input [6-1:0] sram_addr_c1,
    input [6-1:0] sram_addr_c2,
    input [6-1:0] sram_addr_c3,
    input [9-1:0] sram_raddr_weight,
    input [6-1:0] sram_raddr_bias,
    output reg [6-1:0] sram_addr_a0_reg,
    output reg [6-1:0] sram_addr_a1_reg,
    output reg [6-1:0] sram_addr_a2_reg,
    output reg [6-1:0] sram_addr_a3_reg,
    output reg [6-1:0] sram_addr_b0_reg,
    output reg [6-1:0] sram_addr_b1_reg,
    output reg [6-1:0] sram_addr_b2_reg,
    output reg [6-1:0] sram_addr_b3_reg,
    output reg [6-1:0] sram_addr_c0_reg,
    output reg [6-1:0] sram_addr_c1_reg,
    output reg [6-1:0] sram_addr_c2_reg,
    output reg [6-1:0] sram_addr_c3_reg,
    output reg [9-1:0] sram_raddr_weight_reg,
    output reg [6-1:0] sram_raddr_bias_reg,
    


    input sram_wen_a0,
    input sram_wen_a1,
    input sram_wen_a2,
    input sram_wen_a3,
    input sram_wen_b0,
    input sram_wen_b1,
    input sram_wen_b2,
    input sram_wen_b3,
    input sram_wen_c0,
    input sram_wen_c1,
    input sram_wen_c2,
    input sram_wen_c3,
    output reg sram_wen_a0_reg,
    output reg sram_wen_a1_reg,
    output reg sram_wen_a2_reg,
    output reg sram_wen_a3_reg,
    output reg sram_wen_b0_reg,
    output reg sram_wen_b1_reg,
    output reg sram_wen_b2_reg,
    output reg sram_wen_b3_reg,
    output reg sram_wen_c0_reg,
    output reg sram_wen_c1_reg,
    output reg sram_wen_c2_reg,
    output reg sram_wen_c3_reg,
        

    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2,  
    input [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3, 
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a0_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a1_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a2_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_a3_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b0_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b1_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b2_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_b3_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c0_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c1_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c2_reg,  
    output reg [CH_NUM*ACT_PER_ADDR-1:0] sram_wordmask_c3_reg,  
        


    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2,
    input [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_a3_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_b3_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c0_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c1_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c2_reg,
    output reg [CH_NUM*ACT_PER_ADDR*BW_PER_ACT-1:0] sram_wdata_c3_reg
);

always @(posedge clk) begin
    enable_reg <= enable;

    sram_rdata_a0_reg <= sram_rdata_a0;
    sram_rdata_a1_reg <= sram_rdata_a1;
    sram_rdata_a2_reg <= sram_rdata_a2;
    sram_rdata_a3_reg <= sram_rdata_a3;
    sram_rdata_b0_reg <= sram_rdata_b0;
    sram_rdata_b1_reg <= sram_rdata_b1;
    sram_rdata_b2_reg <= sram_rdata_b2;
    sram_rdata_b3_reg <= sram_rdata_b3;
    sram_rdata_c0_reg <= sram_rdata_c0;
    sram_rdata_c1_reg <= sram_rdata_c1;
    sram_rdata_c2_reg <= sram_rdata_c2;
    sram_rdata_c3_reg <= sram_rdata_c3;
    sram_rdata_weight_reg <= sram_rdata_weight;
    sram_rdata_bias_reg <= sram_rdata_bias;
    

    sram_addr_a0_reg <= sram_addr_a0;
    sram_addr_a1_reg <= sram_addr_a1;
    sram_addr_a2_reg <= sram_addr_a2;
    sram_addr_a3_reg <= sram_addr_a3;
    sram_addr_b0_reg <= sram_addr_b0;
    sram_addr_b1_reg <= sram_addr_b1;
    sram_addr_b2_reg <= sram_addr_b2;
    sram_addr_b3_reg <= sram_addr_b3;
    sram_addr_c0_reg <= sram_addr_c0;
    sram_addr_c1_reg <= sram_addr_c1;
    sram_addr_c2_reg <= sram_addr_c2;
    sram_addr_c3_reg <= sram_addr_c3;
    sram_raddr_weight_reg <= sram_raddr_weight;
    sram_raddr_bias_reg <= sram_raddr_bias;
    

    sram_wen_a0_reg <= sram_wen_a0;
    sram_wen_a1_reg <= sram_wen_a1;
    sram_wen_a2_reg <= sram_wen_a2;
    sram_wen_a3_reg <= sram_wen_a3;
    sram_wen_b0_reg <= sram_wen_b0;
    sram_wen_b1_reg <= sram_wen_b1;
    sram_wen_b2_reg <= sram_wen_b2;
    sram_wen_b3_reg <= sram_wen_b3;
    sram_wen_c0_reg <= sram_wen_c0;
    sram_wen_c1_reg <= sram_wen_c1;
    sram_wen_c2_reg <= sram_wen_c2;
    sram_wen_c3_reg <= sram_wen_c3;
        

    sram_wordmask_a0_reg <= sram_wordmask_a0;
    sram_wordmask_a1_reg <= sram_wordmask_a1; 
    sram_wordmask_a2_reg <= sram_wordmask_a2; 
    sram_wordmask_a3_reg <= sram_wordmask_a3; 
    sram_wordmask_b0_reg <= sram_wordmask_b0; 
    sram_wordmask_b1_reg <= sram_wordmask_b1; 
    sram_wordmask_b2_reg <= sram_wordmask_b2; 
    sram_wordmask_b3_reg <= sram_wordmask_b3; 
    sram_wordmask_c0_reg <= sram_wordmask_c0; 
    sram_wordmask_c1_reg <= sram_wordmask_c1; 
    sram_wordmask_c2_reg <= sram_wordmask_c2; 
    sram_wordmask_c3_reg <= sram_wordmask_c3; 
        

    sram_wdata_a0_reg <= sram_wdata_a0;
    sram_wdata_a1_reg <= sram_wdata_a1;
    sram_wdata_a2_reg <= sram_wdata_a2;
    sram_wdata_a3_reg <= sram_wdata_a3;
    sram_wdata_b0_reg <= sram_wdata_b0;
    sram_wdata_b1_reg <= sram_wdata_b1;
    sram_wdata_b2_reg <= sram_wdata_b2;
    sram_wdata_b3_reg <= sram_wdata_b3;
    sram_wdata_c0_reg <= sram_wdata_c0;
    sram_wdata_c1_reg <= sram_wdata_c1;
    sram_wdata_c2_reg <= sram_wdata_c2;
    sram_wdata_c3_reg <= sram_wdata_c3;
    
end



endmodule