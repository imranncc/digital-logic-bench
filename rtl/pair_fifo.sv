module pair_fifo #(parameter integer WIDTH = 8) (
    input wire clk, reset,
    input wire offer,
    input wire [WIDTH-1:0] word_in,
    output wire space,
    output wire valid,
    output wire [WIDTH-1:0] word_out,
    input wire ready
);
    logic [1:0] used;
    logic [WIDTH-1:0] front, back;
    assign valid = !reset && used != 0;
    assign space = !reset && (used < 2 || ready);
    assign word_out = front;

    always_ff @(posedge clk) begin
        if (reset) used <= 0;
        else case ({offer && space, valid && ready})
            2'b10: begin
                if (used == 0) front <= word_in;
                else back <= word_in;
                used <= used + 1'b1;
            end
            2'b01: begin
                front <= back;
                used <= used - 1'b1;
            end
            2'b11: begin
                // A full exchange retires the head before appending.
                front <= (used == 2) ? back : word_in;
                if (used == 2) back <= word_in;
            end
            default: ;
        endcase
    end
endmodule
