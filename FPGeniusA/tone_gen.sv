// gerador de onda quadrada
module tone_gen #(
	parameter int HP_W = 19
) (
	input  logic            clk, rst,
	input  logic            enable,
	input  logic [HP_W-1:0] half_period,
	output logic            tone
);

	logic [HP_W-1:0] cnt;

	always_ff @(posedge clk or posedge rst)
		if (rst) begin
			cnt  <= '0;
			tone <= 1'b0;
		end
		else if (!enable || half_period == 0) begin
			cnt  <= '0;
			tone <= 1'b0;
		end
		else if (cnt >= half_period - 1'b1) begin // >= e nao == pra se recuperar se o periodo mudar
			cnt  <= '0;
			tone <= ~tone;
		end
		else
			cnt <= cnt + 1'b1;

endmodule
