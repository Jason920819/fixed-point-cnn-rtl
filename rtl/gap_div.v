module gap_div (
    input clk,
    input start,
    input [15:0] dividend_in, 
    // divisor is 25

    output reg [11:0] quotient,
    output reg ready
);

localparam IDLE = 1'b0;
localparam DIV  = 1'b1;

reg [3:0] cnt, cnt_nx;
reg state, state_nx;
reg [15:0] dividend, dividend_nx;
reg [15:0] divisor, divisor_nx;
reg [11:0] quotient_nx;

wire [15:0] subtract_out;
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
    cnt_nx = 4'd11;
    dividend_nx = dividend;
    divisor_nx = divisor;
    quotient_nx = quotient;
    ready = 1'b0;

    if (start) begin
        state_nx = DIV;
    end
    else if (state == DIV) begin
        cnt_nx = cnt - 1;
        if (cnt == 0) begin
            state_nx = IDLE;
            cnt_nx = 4'd11;
            ready = 1'b1;
        end
    end

    if (start) begin
        dividend_nx = dividend_in;
        divisor_nx = 25600; // 25 << 10;
        quotient_nx = 0;
    end
    else if ((state == DIV) & (cnt != 0)) begin
        quotient_nx = {1'b0, quotient[9:0], 1'b0};
        if (dividend >= divisor) begin
            dividend_nx = subtract_out;
            quotient_nx[0] = 1'b1;
        end
        divisor_nx = {1'b0, divisor[15:1]};
    end
end
    
endmodule