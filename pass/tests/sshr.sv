module sshr(
    input clk,
    input signed [7:0] data,
    input [2:0] amount,
    output observed
);
    reg signed [7:0] data_q;
    reg [2:0] amount_q;
    wire signed [7:0] shifted = data_q >>> amount_q;

    always @(posedge clk) begin
        data_q <= data;
        amount_q <= amount;
    end

    assign observed = shifted[0];
endmodule
