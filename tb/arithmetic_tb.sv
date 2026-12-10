`timescale 1ns / 1ps
module arithmetic_tb;
    logic clk=0;
    logic signed [11:0] act[0:8];
    logic signed [7:0] weight[0:8];
    wire signed [20:0] sums[0:2];
    logic [11:0] pool_input[0:3], conv;
    wire [11:0] pooled, residual;
    int expected;
    always #5 clk=!clk;

    kernel dut (
        .clk(clk),
        .data0(act[0]), .data1(act[1]), .data2(act[2]),
        .data3(act[3]), .data4(act[4]), .data5(act[5]),
        .data6(act[6]), .data7(act[7]), .data8(act[8]),
        .weight0(weight[0]), .weight1(weight[1]), .weight2(weight[2]),
        .weight3(weight[3]), .weight4(weight[4]), .weight5(weight[5]),
        .weight6(weight[6]), .weight7(weight[7]), .weight8(weight[8]),
        .kernel_out0(sums[0]), .kernel_out1(sums[1]), .kernel_out2(sums[2])
    );
    maxpool pooling (
        .out_data0_reg(pool_input[0]), .out_data1_reg(pool_input[1]),
        .out_data2_reg(pool_input[2]), .out_data3_reg(pool_input[3]),
        .maxpool_out(pooled)
    );
    residue residual_add (.clk(clk), .maxpool(pooled), .conv3(conv), .residue_out_reg(residual));

    initial begin
        @(negedge clk);
        for(int i=0;i<9;i++) begin
            act[i]=12'(i*479-2048);
            weight[i]=8'(127-i*29);
        end
        pool_input[0]=12'd14; pool_input[1]=12'd75;
        pool_input[2]=12'd23; pool_input[3]=12'd8;
        conv=12'd100;
        @(negedge clk);
        for(int row=0;row<3;row++) begin
            expected=0;
            for(int col=0;col<3;col++) expected+=int'(act[3*row+col])*int'(weight[3*row+col]);
            if(int'(sums[row]) !== expected) $fatal(1,"Signed kernel row %0d mismatch",row);
        end
        if(pooled !== 75 || residual !== 175) $fatal(1,"Max pooling or residual add mismatch");
        conv=12'd2040;
        @(negedge clk);
        if(residual !== 2047) $fatal(1,"Residual saturation mismatch");
        $display("PASS signed kernel row MACs, max pooling, residual sum and saturation");
        $finish;
    end
endmodule
