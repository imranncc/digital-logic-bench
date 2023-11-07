module merge_test;
    bit clk, reset, ready;
    bit [1:0] request;
    bit [7:0] left, right;
    wire [1:0] take;
    wire valid;
    wire [8:0] word_out;
    stream_merge dut(.*);
    integer input_file, cycle;
    string path;

    initial begin
        if (!$value$plusargs("vectors=%s",path)) $fatal(1,"missing vectors");
        input_file = $fopen(path,"r");
        if (!input_file) $fatal(1,"cannot read vectors");
        cycle = 0;
        while ($fscanf(input_file,"%d %d %d %d %d",reset,request,left,right,ready) == 5) begin
            #2;
            $display("%0d %0d %0d %0d",cycle,take,valid,valid ? word_out : 0);
            clk = 1; #2; clk = 0;
            cycle = cycle + 1;
        end
        $fclose(input_file);
    end
endmodule
