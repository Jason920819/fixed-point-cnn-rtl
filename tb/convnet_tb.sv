`timescale 1ns / 1ps
module convnet_tb;
    logic clk=0, srst_n=0, enable=0;
    wire valid;
    wire [5:0] addr[0:11];
    wire wen[0:11];
    wire [15:0] wordmask[0:11];
    wire [191:0] wdata[0:11];
    logic [191:0] rdata[0:11];
    logic [191:0] memory[0:11][0:63];
    wire [8:0] weight_addr;
    wire [5:0] bias_addr;
    logic [71:0] weight_data;
    logic [7:0] bias_data;
    bit biased, weighted;
    bit [9:0] written=0;
    int result_writes=0, cycles=0;
    int total, probability, expected;
    localparam integer Q23=8388608;
    localparam integer SOFTMAX_STATE=4;
    localparam integer CONV1=(4*9*16+32)/64;
    localparam integer CONV2=(10*9*CONV1+32)/64;
    // The stride-two branch reads CONV1 in parallel with CONV2 and max pooling.
    localparam integer CONV3=(10*9*CONV1+32)/64;
    localparam integer CONSTANT_LOGIT=CONV2+CONV3;

    ConvNet_top dut (
        .clk(clk), .srst_n(srst_n), .enable(enable), .valid(valid),
        .sram_raddr_weight(weight_addr), .sram_raddr_bias(bias_addr),
        .sram_rdata_weight(weight_data), .sram_rdata_bias(bias_data),
        .sram_rdata_a0(rdata[0]),
        .sram_addr_a0(addr[0]),
        .sram_wen_a0(wen[0]),
        .sram_wordmask_a0(wordmask[0]),
        .sram_wdata_a0(wdata[0]),
        .sram_rdata_a1(rdata[1]),
        .sram_addr_a1(addr[1]),
        .sram_wen_a1(wen[1]),
        .sram_wordmask_a1(wordmask[1]),
        .sram_wdata_a1(wdata[1]),
        .sram_rdata_a2(rdata[2]),
        .sram_addr_a2(addr[2]),
        .sram_wen_a2(wen[2]),
        .sram_wordmask_a2(wordmask[2]),
        .sram_wdata_a2(wdata[2]),
        .sram_rdata_a3(rdata[3]),
        .sram_addr_a3(addr[3]),
        .sram_wen_a3(wen[3]),
        .sram_wordmask_a3(wordmask[3]),
        .sram_wdata_a3(wdata[3]),
        .sram_rdata_b0(rdata[4]),
        .sram_addr_b0(addr[4]),
        .sram_wen_b0(wen[4]),
        .sram_wordmask_b0(wordmask[4]),
        .sram_wdata_b0(wdata[4]),
        .sram_rdata_b1(rdata[5]),
        .sram_addr_b1(addr[5]),
        .sram_wen_b1(wen[5]),
        .sram_wordmask_b1(wordmask[5]),
        .sram_wdata_b1(wdata[5]),
        .sram_rdata_b2(rdata[6]),
        .sram_addr_b2(addr[6]),
        .sram_wen_b2(wen[6]),
        .sram_wordmask_b2(wordmask[6]),
        .sram_wdata_b2(wdata[6]),
        .sram_rdata_b3(rdata[7]),
        .sram_addr_b3(addr[7]),
        .sram_wen_b3(wen[7]),
        .sram_wordmask_b3(wordmask[7]),
        .sram_wdata_b3(wdata[7]),
        .sram_rdata_c0(rdata[8]),
        .sram_addr_c0(addr[8]),
        .sram_wen_c0(wen[8]),
        .sram_wordmask_c0(wordmask[8]),
        .sram_wdata_c0(wdata[8]),
        .sram_rdata_c1(rdata[9]),
        .sram_addr_c1(addr[9]),
        .sram_wen_c1(wen[9]),
        .sram_wordmask_c1(wordmask[9]),
        .sram_wdata_c1(wdata[9]),
        .sram_rdata_c2(rdata[10]),
        .sram_addr_c2(addr[10]),
        .sram_wen_c2(wen[10]),
        .sram_wordmask_c2(wordmask[10]),
        .sram_wdata_c2(wdata[10]),
        .sram_rdata_c3(rdata[11]),
        .sram_addr_c3(addr[11]),
        .sram_wen_c3(wen[11]),
        .sram_wordmask_c3(wordmask[11]),
        .sram_wdata_c3(wdata[11])
    );
    always #5 clk=!clk;
    always @(posedge clk) begin
        weight_data <= weighted ? {9{8'd1}} : 72'd0;
        bias_data <= (biased && bias_addr == 20) ? 8'd64 : 8'd0;
        for (int bank=0;bank<12;bank++) begin
            rdata[bank] <= memory[bank][addr[bank]];
            if (wen[bank] === 1'b0)
                for (int lane=0;lane<16;lane++)
                    if (!wordmask[bank][lane])
                        memory[bank][addr[bank]][12*lane+:12] <= wdata[bank][12*lane+:12];
        end
        if (srst_n && dut.top.state == SOFTMAX_STATE && wen[8] === 1'b0) begin
            if (addr[8] >= 10 || written[addr[8]])
                $fatal(1,"Unexpected or duplicate probability at C0[%0d]",addr[8]);
            if (wdata[8][191:24] !== 0 || wordmask[8] !== 0)
                $fatal(1,"Invalid probability write format at C0[%0d]",addr[8]);
            written[addr[8]] <= 1;
            result_writes <= result_writes+1;
        end
    end

    initial begin
        biased=$test$plusargs("biased");
        weighted=$test$plusargs("weighted");
        if (biased && weighted) $fatal(1,"Select only one test case");
        for (int bank=0;bank<12;bank++)
            for (int address=0;address<64;address++) begin
                memory[bank][address]=0;
                if(bank<4)
                    for(int lane=0;lane<16;lane++)
                        memory[bank][address][12*lane+:12]=weighted ? 12'd16
                            : 12'((address*17+bank*5+lane*11)%256);
            end
        repeat (5) @(negedge clk);
        srst_n=1;
        enable=1;
        @(negedge clk);
        enable=0;
        while (valid !== 1'b1 && cycles < 2500) begin
            @(negedge clk);
            cycles++;
        end
        if (valid !== 1'b1 || result_writes != 10 || written !== 10'h3ff)
            $fatal(1,"Expected ten output writes and completion, got %0d writes in %0d cycles",result_writes,cycles);

        total=0;
        for (int i=0;i<10;i++) begin
            if (weighted && dut.top.calculate_unit.softmax.gap[i] !== 12'(CONSTANT_LOGIT))
                $fatal(1,"Class %0d: pooled logit %0d, expected %0d",i,
                       dut.top.calculate_unit.softmax.gap[i],CONSTANT_LOGIT);
            if ((^memory[8][i][23:0]) === 1'bx)
                $fatal(1,"Unknown probability at class %0d",i);
            probability=int'(memory[8][i][23:0]);
            expected=838861;
            if (biased)
                expected=(i==0) ? $rtoi(Q23*$exp(1.0)/($exp(1.0)+9.0)+0.5)
                                : $rtoi(Q23/($exp(1.0)+9.0)+0.5);
            if (probability<expected-32 || probability>expected+32)
                $fatal(1,"Class %0d: probability %0d, expected %0d",i,probability,expected);
            total+=probability;
        end
        if (total < Q23-320 || total > Q23+320) $fatal(1,"Probabilities sum to %0d",total);
        $display("PASS ConvNet pipeline: biased=%0d weighted=%0d, ten Q1.23 outputs, %0d clocks to completion",biased,weighted,cycles);
        $finish;
    end
endmodule
