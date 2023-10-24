module mux_test;
    bit clk, reset, space;
    bit [1:0] request;
    wire [1:0] take;
    wire offer;
    wire [8:0] tagged_word;
    turn_mux dut(.*, .left(8'h19), .right(8'h73));

    task automatic step(input bit rst, input bit [1:0] req,
                        input bit room, source);
        reset = rst; request = req; space = room;
        #2;
        if (offer !== (!rst && |req) ||
            take !== ((offer && room) ? (source ? 2 : 1) : 0) ||
            (offer && tagged_word !== (source ? 9'h173 : 9'h019)))
            $fatal(1,"t=%0t take=%b offer=%b data=%h",$time,take,offer,tagged_word);
        clk = 1; #2; clk = 0;
    endtask

    initial begin
        step(1,3,1,0);
        step(0,0,1,0);
        step(0,2,0,1);
        step(0,3,0,1);
        step(0,3,1,1);
        repeat (8) begin
            step(0,3,1,0);
            step(0,3,1,1);
        end
        step(0,2,0,1);
        step(1,3,1,0);
        step(0,3,1,0);
        $display("PASS mux");
    end
endmodule
