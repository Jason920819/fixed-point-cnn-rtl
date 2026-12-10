module gap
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
    input [5:0] page_cnt,
    input [3:0] channel_cnt,
    input [2:0] time_cnt,
    
    input [BW_PER_ACT-1:0] residue_out_reg,

    output [BW_PER_ACT-1:0] gap_out,
    output ready
);

    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    reg [15:0] gap_sum_reg, gap_sum;
    wire start;

    always @(posedge clk) begin
        gap_sum_reg <= gap_sum;
    end
    always @* begin
        gap_sum = 0;
        case(state)
            CONV2_3:begin
                if(time_cnt == 1) begin
                    if(channel_cnt == 0 && page_cnt == 0) gap_sum = 0;
                    else if (channel_cnt == 0 && page_cnt == 1) gap_sum = 0;
                    else if (page_cnt == 2) gap_sum = 12 + residue_out_reg;
                    else gap_sum = gap_sum_reg + residue_out_reg;
                end else begin
                    gap_sum = gap_sum_reg;
                end
            end
            default:gap_sum = 0;
        endcase
    end
    /*always @* begin
        gap_out = 0;
        case(state)
            CONV2_3:begin
                if(time_cnt == 2) begin
                    if(channel_cnt == 0 && page_cnt == 2) gap_out = 0;
                    else if(page_cnt == 26 || page_cnt == 1) gap_out = gap_sum_reg / 25;
                    else gap_out = 0;
                end else gap_out = 0;
            end
            default:gap_out = 0;
        endcase
    end */
    assign start = (channel_cnt != 0 && page_cnt == 1);
    gap_div gap_div(
        .clk(clk),
        .start(start),
        .dividend_in(gap_sum_reg),

        .quotient(gap_out),
        .ready(ready)
    );

endmodule