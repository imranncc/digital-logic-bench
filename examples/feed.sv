`include "sim/stream_guard.sv"
module feed_test #(parameter integer WIDTH = 8);
    bit clk, reset;
    bit [1:0] request, ready;
    bit [WIDTH-1:0] left, right;
    wire [1:0] take, valid;
    wire [WIDTH:0] word_out;
    dual_feed #(WIDTH) dut(.*);
    wire [2:0] a,b,c,d;
    stream_guard #(WIDTH) in0(clk,reset,request[0],take[0],left,a);
    stream_guard #(WIDTH) in1(clk,reset,request[1],take[1],right,b);
    stream_guard #(WIDTH+1) out0(clk,reset,valid[0],ready[0],word_out,c);
    stream_guard #(WIDTH+1) out1(clk,reset,valid[1],ready[1],word_out,d);
    integer n, fd;
    string path;
    initial begin
        if (!$value$plusargs("vectors=%s",path)) $fatal(1,"no vectors");
        fd = $fopen(path,"r");
        if (!fd) $fatal(1,"open failed");
        n = 0;
        while ($fscanf(fd,"%d %d %d %d %d",reset,request,left,right,ready) == 5) begin
            #2;
            if ({a,b,c,d} !== 0) $fatal(1,"cycle %0d faults %b",n,{a,b,c,d});
            $display("%0d %0d %0d %0d",n,take,valid,valid ? word_out : 0);
            clk = 1; #2; clk = 0;
            n = n + 1;
        end
        $fclose(fd);
    end
endmodule
