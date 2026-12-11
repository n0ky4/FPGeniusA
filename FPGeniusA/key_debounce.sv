`include "genius_config.svh"

module key_debounce #(
	parameter int N      = 4,
	parameter bit ENABLE = 1'b1 // 0 = passa direto
) (
	input  logic         clk,
	input  logic         tick, // pulso a cada 1 ms
	input  logic [N-1:0] in, // 1 = apertado, ja sincronizado
	output logic [N-1:0] out
);

	generate
		if (!ENABLE) begin : g_bypass
			assign out = in;
		end
		else begin : g_filter
			localparam int LIMIT = `DEB_TICKS;
			localparam int CNT_W = ($clog2(LIMIT + 1) < 1) ? 1 : $clog2(LIMIT + 1);

			genvar i;
			for (i = 0; i < N; i = i + 1) begin : g_key
				logic             st; // saida estavel
				logic [CNT_W-1:0] cnt; // ticks seguidos diferente de st

				initial begin st = 1'b0; cnt = '0; end

				always_ff @(posedge clk)
					if (in[i] == st)
						cnt <= '0;
					else if (tick) begin
						if (cnt >= LIMIT - 1) begin
							st  <= in[i];
							cnt <= '0;
						end
						else
							cnt <= cnt + 1'b1;
					end

				assign out[i] = st;
			end
		end
	endgenerate

endmodule
