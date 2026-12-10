module residue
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
    input [BW_PER_ACT-1:0] maxpool,
    input [BW_PER_ACT-1:0] conv3,
    output reg [BW_PER_ACT-1:0] residue_out_reg
);
    reg [12:0] residue_tmp;
    reg [BW_PER_ACT-1:0] residue_out;

    always @(posedge clk) begin
        residue_out_reg <= residue_out;
    end
    always @* begin
        residue_tmp = maxpool + conv3;

        if(residue_tmp > 2047) residue_out = 2047;
        else residue_out = residue_tmp;
    end


endmodule