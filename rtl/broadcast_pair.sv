module broadcast_pair #(parameter integer WIDTH = 8) (
    input wire clk, reset, offer,
    input wire [WIDTH-1:0] word_in,
    output wire space,
    output wire [1:0] valid,
    output wire [WIDTH-1:0] word_out,
    input wire [1:0] ready
);
    logic [1:0] pending;
    logic [WIDTH-1:0] stored;
    wire [1:0] remaining = pending & ~ready;

    assign valid = reset ? 2'b00 : pending;
    assign word_out = stored;
    assign space = !reset && remaining == 0;

    always_ff @(posedge clk) begin
        if (reset) pending <= 0;
        else if (offer && space) begin
            stored <= word_in;
            pending <= 2'b11;
        end else pending <= remaining;
    end
endmodule
