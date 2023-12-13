module broadcast_test;
    bit clk, reset, offer;
    bit [1:0] ready;
    bit [7:0] word_in;
    wire space;
    wire [1:0] valid;
    wire [7:0] word_out;
    broadcast_pair dut(.*);
    task automatic step(input bit rst, push, input byte d, input bit [1:0] r,
                        input bit room, input bit [1:0] mask, input byte head);
        reset = rst; offer = push; word_in = d; ready = r;
        #2;
        if ({space,valid} !== {room,mask} || (mask != 0 && word_out !== head))
            $fatal(1,"t=%0t space=%b mask=%b data=%h",$time,space,valid,word_out);
        clk = 1; #2; clk = 0;
    endtask
    initial begin
        step(1,1,9,3, 0,0,0);
        step(0,1,7,3, 1,0,0);
        step(0,1,8,1, 0,3,7);
        step(0,1,8,1, 0,2,7);
        step(0,1,8,2, 1,2,7);
        step(0,1,9,3, 1,3,8);
        step(0,0,0,2, 0,3,9);
        step(1,0,0,1, 0,0,0);
        step(0,0,0,3, 1,0,0);
        $display("PASS broadcast");
    end
endmodule
