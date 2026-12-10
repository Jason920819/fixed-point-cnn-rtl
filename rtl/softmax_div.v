module softmax_div (
    input clk,
    input start,
    input [36:0] dividend_in, 
    input [39:0] divisor_in,

    output reg [23:0] result
);

localparam IDLE = 1'b0;
localparam DIV  = 1'b1;

reg [4:0] cnt, cnt_nx;
reg state, state_nx;
reg [39:0] dividend, dividend_nx;
reg [39:0] divisor, divisor_nx;
reg [24:0] quotient, quotient_nx;

reg [24:0] result_tmp;

wire [39:0] subtract_out;
assign subtract_out = dividend - divisor;

always @(posedge clk) begin
    state <= state_nx;
    cnt <= cnt_nx;
    dividend <= dividend_nx;
    divisor <= divisor_nx;
    quotient <= quotient_nx;
end

always @(*) begin
    state_nx = state;
    cnt_nx = 5'd25;
    dividend_nx = dividend;
    divisor_nx = divisor;
    quotient_nx = quotient;
    result = result_tmp[24:1];
    result_tmp = quotient + 1;

    if (start) begin
        state_nx = DIV;
    end
    else if (state == DIV) begin
        cnt_nx = cnt - 1;
        if (cnt == 0) begin
            state_nx = IDLE;
            cnt_nx = 5'd25;
            result_tmp = quotient + 1;
            result = result_tmp[24:1];
        end
    end

    if (start) begin
        dividend_nx = dividend_in;
        divisor_nx = divisor_in; 
        quotient_nx = 0;
    end
    else if ((state == DIV) & (cnt != 0)) begin
        quotient_nx = {quotient[23:0], 1'b0};
        if (dividend >= divisor) begin
            dividend_nx = subtract_out;
            quotient_nx[0] = 1'b1;
        end
        divisor_nx = {1'b0, divisor[39:1]};
    end
end
    
endmodule
