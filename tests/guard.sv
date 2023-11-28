`include "sim/stream_guard.sv"
module guard_test;
    bit clk, reset;
    logic valid, ready;
    logic [7:0] data;
    wire [2:0] fault;
    stream_guard dut(.*);
    task automatic step(input bit rst, input logic v,r,
                        input logic [7:0] d, input logic [2:0] expected);
        reset = rst; valid = v; ready = r; data = d;
        #2;
        if (fault !== expected)
            $fatal(1,"t=%0t expected=%b fault=%b",$time,expected,fault);
        clk = 1; #2; clk = 0;
    endtask
    initial begin
        step(1,0,0,'x,0);
        step(0,0,1,'x,0);
        step(0,1,0,21,0);
        step(0,1,1,22,2);
        step(0,1,0,31,0);
        step(0,0,0,31,1);
        step(0,1,1,'x,4);
        step(0,1,0,41,0);
        step(1,0,0,'x,0);
        step(0,1,1,42,0);
        step(0,1,1,43,0);
        step(0,0,1'bz,0,4);
        $display("PASS guard");
    end
endmodule
