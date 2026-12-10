module FSM
#(
    parameter CH_NUM = 4,
    parameter ACT_PER_ADDR = 4,
    parameter BW_PER_ACT = 12,
    parameter WEIGHT_PER_ADDR = 9,
    parameter BIAS_PER_ADDR = 1,
    parameter BW_PER_PARAM = 8,
    
    parameter CONV1_FINISH_DELAY = 3+2 // the number behide is the stage of pipeline
)
(   
    input clk,
    input srst_n,
    input enable_reg,

    output reg [2:0] state,
    output reg [5:0] page_cnt,
    output reg [3:0] channel_cnt,
    output reg [2:0] time_cnt,
    output reg [5:0] final_cnt,
    output reg valid
);
    localparam IDLE = 3'd0;
    localparam LOAD = 3'd1;
    localparam CONV1 = 3'd2;
    localparam CONV2_3 = 3'd3;
    localparam GAP_SOFTMAX = 3'd4;

    reg [2:0] nx_state;
    reg [6:0] nx_page_cnt;
    reg [3:0] nx_channel_cnt;
    reg [2:0] nx_time_cnt;
    reg [5:0] nx_final_cnt;

    // state
    always @(posedge clk) begin
        if(~srst_n) state <= IDLE;
        else state <= nx_state;
    end
    always @* begin
        case(state)
            IDLE:begin
                if(enable_reg) nx_state = LOAD;
                else nx_state = IDLE;
            end
            LOAD:begin
                if(page_cnt == 6'd8) nx_state = CONV1;
                else nx_state = LOAD;
            end
            CONV1:begin
                if(channel_cnt == 9 && page_cnt == 35 && time_cnt == CONV1_FINISH_DELAY) nx_state = CONV2_3;
                else nx_state = CONV1;
            end
            CONV2_3:begin
                if(final_cnt == 10) nx_state = GAP_SOFTMAX;
                else nx_state = CONV2_3;
            end
            GAP_SOFTMAX:begin
                nx_state = GAP_SOFTMAX;
            end
            default:nx_state = IDLE;
        endcase
    end

    // page_cnt
    always @(posedge clk) begin
        page_cnt <= nx_page_cnt;
    end
    always @* begin
        case(state)
            IDLE:begin
                if(enable_reg) nx_page_cnt = 0;
                else nx_page_cnt = 0;
            end
            LOAD:begin
                if(page_cnt == 6'd8) nx_page_cnt = 0;
                else nx_page_cnt = page_cnt + 1;
            end
            CONV1:begin
                if (channel_cnt == 9 && page_cnt == 35 && time_cnt == CONV1_FINISH_DELAY) nx_page_cnt = 0;
                else if(channel_cnt == 9 && page_cnt == 35) nx_page_cnt = 35; 
                else if(page_cnt == 35) nx_page_cnt = 0;
                else nx_page_cnt = page_cnt + 1;
            end
            CONV2_3:begin
                if(channel_cnt == 10 && page_cnt == 24 && time_cnt == 2) nx_page_cnt = 24;
                else if (page_cnt == 24 && time_cnt == 2) nx_page_cnt = 0;
                else if (time_cnt == 2) nx_page_cnt = page_cnt + 1;
                else nx_page_cnt = page_cnt;
            end
            default: nx_page_cnt = 0;
        endcase
    end

    // time_cnt
    always @(posedge clk) begin
        time_cnt <= nx_time_cnt;
    end
    always @* begin
        case(state)
            IDLE:nx_time_cnt = 0;
            LOAD:nx_time_cnt = 0;
            CONV1:begin
                if(channel_cnt == 9 && page_cnt == 35 && time_cnt == CONV1_FINISH_DELAY) nx_time_cnt = 0;
                else if (channel_cnt == 9 && page_cnt == 35) nx_time_cnt = time_cnt + 1;
                else nx_time_cnt = 0;
            end
            CONV2_3:begin
                if(channel_cnt == 10 && page_cnt == 24 && time_cnt == 2) nx_time_cnt = 2;
                else if (time_cnt == 2) nx_time_cnt = 0;
                else nx_time_cnt = time_cnt + 1;
            end
            default:nx_time_cnt = 0;
        endcase
    end

    // channel_cnt
    always @(posedge clk) begin
        channel_cnt <= nx_channel_cnt;
    end
    always @* begin
        case(state)
            IDLE:begin
                nx_channel_cnt = 0;
            end
            LOAD:begin
                nx_channel_cnt = 0;
            end
            CONV1:begin
                if (channel_cnt == 9 && time_cnt == CONV1_FINISH_DELAY) nx_channel_cnt = 0;
                else if(channel_cnt == 9) nx_channel_cnt = 9;
                else if(page_cnt == 35) nx_channel_cnt = channel_cnt + 1;
                else nx_channel_cnt = channel_cnt;
            end
            CONV2_3:begin
                if (channel_cnt == 10 && page_cnt == 24 && time_cnt == 2) nx_channel_cnt = 10;
                else if(page_cnt == 24 && time_cnt == 2) nx_channel_cnt = channel_cnt + 1;
                else nx_channel_cnt = channel_cnt;
            end
            default: nx_channel_cnt = 0;
        endcase
    end

    always @(posedge clk) begin
        final_cnt <= nx_final_cnt;
    end
    always @* begin
        case(state)
            CONV2_3:begin
                if (channel_cnt == 10 && page_cnt == 2 && time_cnt == 1) nx_final_cnt = 1;
                else if (final_cnt == 0) nx_final_cnt = 0;
                else nx_final_cnt = final_cnt + 1;
            end
            GAP_SOFTMAX:begin
                nx_final_cnt = final_cnt + 1;
            end
            default: nx_final_cnt = 0;
        endcase
    end

    // valid
    always @* begin
        if(final_cnt == 60) valid = 1;
        else valid = 0;
    end
endmodule