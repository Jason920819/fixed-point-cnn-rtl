module softmax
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
    input [5:0] final_cnt,
    input [BW_PER_ACT-1:0] gap_out,
    input ready,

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
    integer i;

    reg [BW_PER_ACT-1:0] max_buf, nx_max_buf;

    reg [BW_PER_ACT-1:0] gap [0:9];
    reg [BW_PER_ACT-1:0] nx_gap [0:9];

    reg [BW_PER_ACT-1:0] dif_buf, nx_dif_buf;

    wire [36:0] table_value_reg;

    // Ten equal maximum LUT entries can sum to 10 * 2^36.
    reg [39:0] sum_buf, nx_sum_buf;
    reg [36:0] exp_value [0:9];
    reg [36:0] nx_exp_value [0:9];

    wire start;

    always @(posedge clk) begin
        max_buf <= nx_max_buf;
    end
    always @* begin
        case(state)
            CONV2_3:begin
                if(ready) begin
                    if(gap_out > max_buf) nx_max_buf = gap_out;
                    else nx_max_buf = max_buf;
                end else begin
                    nx_max_buf = max_buf;
                end
            end
            GAP_SOFTMAX:nx_max_buf = max_buf;
            default:nx_max_buf = 0;
        endcase
    end

    always @(posedge clk) begin
        for (i=0;i<10;i=i+1) begin
            gap[i] <= nx_gap[i];
        end
    end
    always @* begin
        case(state)
            CONV2_3:begin
                if(ready) begin
                    for (i=0;i<9;i=i+1) begin
                        nx_gap[i] = gap[i+1];
                    end
                    nx_gap[9] = gap_out;
                end else begin
                    for (i=0;i<10;i=i+1) begin
                        nx_gap[i] = gap[i];
                    end
                end
            end
            GAP_SOFTMAX:begin
                for (i=0;i<10;i=i+1) begin
                    nx_gap[i] = gap[i];
                end
            end
            default:begin
                for (i=0;i<10;i=i+1) begin
                    nx_gap[i] = 0;
                end
            end
        endcase
    end

    always @(posedge clk) begin
        dif_buf <= nx_dif_buf;
    end
    always @* begin
        case(state)
            GAP_SOFTMAX:begin
                nx_dif_buf = 0;
                case(final_cnt)
                    11:nx_dif_buf = gap[0] - max_buf;
                    12:nx_dif_buf = gap[1] - max_buf;
                    13:nx_dif_buf = gap[2] - max_buf;
                    14:nx_dif_buf = gap[3] - max_buf;
                    15:nx_dif_buf = gap[4] - max_buf;
                    16:nx_dif_buf = gap[5] - max_buf;
                    17:nx_dif_buf = gap[6] - max_buf;
                    18:nx_dif_buf = gap[7] - max_buf;
                    19:nx_dif_buf = gap[8] - max_buf;
                    20:nx_dif_buf = gap[9] - max_buf;
                endcase
            end
            default:nx_dif_buf = 0;
        endcase
    end

    softmax_table softmax_table(
        .clk(clk),
        .dif_buf(dif_buf),
        .table_value_reg(table_value_reg)
    );

    always @(posedge clk) begin
        sum_buf <= nx_sum_buf;
    end
    always @* begin
        case(state)
            GAP_SOFTMAX:begin
                nx_sum_buf = sum_buf;
                case(final_cnt)
                    13, 14, 15, 16, 17, 
                    18, 19, 20, 21, 22 :nx_sum_buf = sum_buf + table_value_reg;
                endcase
            end
            default:nx_sum_buf = 0;
        endcase
    end

    always @(posedge clk) begin
        for (i=0;i<10;i=i+1) begin
            exp_value[i] <= nx_exp_value[i];
        end
    end
    always @* begin
        case(state)
            GAP_SOFTMAX:begin
                for (i=0;i<10;i=i+1) begin
                    nx_exp_value[i] = exp_value[i];
                end
                case(final_cnt)
                    13, 14, 15, 16, 17, 
                    18, 19, 20, 21, 22 :begin
                        for (i=0;i<9;i=i+1) begin
                            nx_exp_value[i] = exp_value[i+1];
                        end
                        nx_exp_value[9] = table_value_reg;
                    end
                endcase
            end
            default:begin
                for (i=0;i<10;i=i+1) begin
                    nx_exp_value[i] = 0;
                end
            end
        endcase
    end

    
    assign start = (final_cnt == 23);

    softmax_div softmax_div0(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[0]), 
        .divisor_in(sum_buf),

        .result(result0)
    );
    softmax_div softmax_div1(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[1]), 
        .divisor_in(sum_buf),

        .result(result1)
    );
    softmax_div softmax_div2(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[2]), 
        .divisor_in(sum_buf),

        .result(result2)
    );
    softmax_div softmax_div3(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[3]), 
        .divisor_in(sum_buf),

        .result(result3)
    );
    softmax_div softmax_div4(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[4]), 
        .divisor_in(sum_buf),

        .result(result4)
    );
    softmax_div softmax_div5(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[5]), 
        .divisor_in(sum_buf),

        .result(result5)
    );
    softmax_div softmax_div6(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[6]), 
        .divisor_in(sum_buf),

        .result(result6)
    );
    softmax_div softmax_div7(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[7]), 
        .divisor_in(sum_buf),

        .result(result7)
    );
    softmax_div softmax_div8(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[8]), 
        .divisor_in(sum_buf),

        .result(result8)
    );
    softmax_div softmax_div9(
        .clk(clk),
        .start(start),
        .dividend_in(exp_value[9]), 
        .divisor_in(sum_buf),

        .result(result9)
    );

endmodule
