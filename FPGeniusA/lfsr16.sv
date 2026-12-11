`include "genius_config.svh"

// lfsr de 16 bits que roda livre, os 2 bits de baixo viram a cor sorteada
module lfsr16 (
	input  logic clk,
	output logic [1:0] rnd
);

	logic [15:0] q;

	initial q = `LFSR_SEED;

	always_ff @(posedge clk) begin
		q <= {q[14:0], q[15] ^ q[14] ^ q[12] ^ q[3]};
	end

	assign rnd = q[1:0];

endmodule
