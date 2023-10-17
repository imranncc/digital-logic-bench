module fifo_test;
    bit clk, reset, offer, ready;
    bit [7:0] word_in;
    wire space, valid;
    wire [7:0] word_out;
    pair_fifo dut(.*);

    task automatic step(input bit rst, push, pop, input byte data,
                        input bit can_push, present, input byte head);
        reset = rst; offer = push; ready = pop; word_in = data;
        #2;
        if ({space,valid} !== {can_push,present} || (present && word_out !== head))
            $fatal(1,"t=%0t space=%b valid=%b head=%h", $time,space,valid,word_out);
        clk = 1; #2; clk = 0;
    endtask

    initial begin
        step(1,1,1,99, 0,0,0);
        step(0,1,1,12, 1,0,0);
        step(0,1,0,34, 1,1,12);
        step(0,1,0,56, 0,1,12);
        step(0,1,1,56, 1,1,12);
        step(0,0,1,0,  1,1,34);
        step(0,1,1,78, 1,1,56);
        step(0,0,1,0,  1,1,78);
        step(0,0,1,0,  1,0,0);
        $display("PASS fifo");
    end
endmodule
