module dual_feed #(parameter integer WIDTH = 8) (
    input wire clk, reset,
    input wire [1:0] request,
    input wire [WIDTH-1:0] left, right,
    output wire [1:0] take,
    output wire [1:0] valid,
    output wire [WIDTH:0] word_out,
    input wire [1:0] ready
);
    wire available, advance;
    wire [WIDTH:0] head;
    stream_merge #(WIDTH) merge_inputs(
        .clk(clk), .reset(reset), .request(request), .left(left), .right(right),
        .take(take), .valid(available), .word_out(head), .ready(advance)
    );
    broadcast_pair #(WIDTH+1) deliver(
        .clk(clk), .reset(reset), .offer(available), .word_in(head),
        .space(advance), .valid(valid), .word_out(word_out), .ready(ready)
    );
endmodule
