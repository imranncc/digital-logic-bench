// Passive simulation checker. Sample fault immediately before the rising edge.
module stream_guard #(parameter integer WIDTH = 8) (
    input wire clk, reset, valid, ready,
    input wire [WIDTH-1:0] data,
    output logic [2:0] fault
);
    logic waiting;
    logic [WIDTH-1:0] held;
    always_comb begin
        fault = 0;
        if (reset === 1'bx || reset === 1'bz)
            fault[2] = 1;
        else if (!reset) begin
            fault[0] = waiting && valid === 1'b0;
            fault[1] = waiting && valid === 1'b1 && data !== held;
            fault[2] = (^({valid,ready}) === 1'bx) ||
                       (valid === 1'b1 && ^data === 1'bx);
        end
    end
    always_ff @(posedge clk) begin
        if (reset) waiting <= 0;
        else begin
            waiting <= valid && !ready;
            held <= data;
        end
    end
endmodule
