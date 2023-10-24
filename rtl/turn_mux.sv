module turn_mux #(parameter integer WIDTH = 8) (
    input wire clk, reset,
    input wire [1:0] request,
    input wire [WIDTH-1:0] left, right,
    output wire [1:0] take,
    output wire offer,
    output wire [WIDTH:0] tagged_word,
    input wire space
);
    logic turn, locked, owner;
    wire selected = locked ? owner : (request == 2'b11 ? turn : request[1]);
    assign offer = !reset && |request;
    assign tagged_word = {selected, selected ? right : left};
    assign take = (offer && space) ? (selected ? 2'b10 : 2'b01) : 2'b00;

    always_ff @(posedge clk) begin
        if (reset) begin
            turn <= 0;
            locked <= 0;
        end else if (offer) begin
            locked <= !space;
            if (space) turn <= !selected;
            else owner <= selected;
        end
    end
endmodule
