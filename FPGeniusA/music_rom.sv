`include "genius_config.svh"

// junta as 3 roms de musica e escolhe a saida pelo song (0 = j1, 1 = j2, 2 = empate)
module music_rom (
	input  logic        clk,
	input  logic [1:0]  song,
	input  logic [9:0]  addr,
	output logic [42:0] data
);

	logic [42:0] d_j1, d_j2, d_empate;

	rom_hino_j1     u_rom_j1     (.clk(clk), .addr(addr), .data(d_j1));
	rom_hino_j2     u_rom_j2     (.clk(clk), .addr(addr), .data(d_j2));
	rom_hino_empate u_rom_empate (.clk(clk), .addr(addr), .data(d_empate));

	always_comb
		case (song)
			`MUS_SONG_J1:     data = d_j1;
			`MUS_SONG_J2:     data = d_j2;
			`MUS_SONG_EMPATE: data = d_empate;
			default:          data = 43'd0;
		endcase

endmodule
