module stream_merge #(parameter integer WIDTH = 8) (
    input wire clk, reset,
    input wire [1:0] request,
    input wire [WIDTH-1:0] left, right,
    output wire [1:0] take,
    output wire valid,
    output wire [WIDTH:0] word_out,
    input wire ready
);
    wire offer, space;
    wire [WIDTH:0] tagged_word;
    turn_mux #(WIDTH) select_input(.*);
    pair_fifo #(WIDTH+1) buffer_words(.*, .word_in(tagged_word));
endmodule
