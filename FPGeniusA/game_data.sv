`include "genius_config.svh"

// sequencia (ram + lfsr), pontuacoes, recorde e quem ganhou
module game_data (
	input  logic clk,
	input  logic rst_all,
	input  logic rst_game,
	input  logic draw,
	input  logic seq_clr,
	input  logic idx_clr,
	input  logic idx_inc,
	input  logic score_inc,
	input  logic rec_chk,
	input  logic player,
	input  logic [1:0] key_color,

	output logic match,
	output logic last,
	output logic full,
	output logic [1:0] cur_color,
	output logic p1_win,
	output logic p2_win,
	output logic [7:0] score1,
	output logic [7:0] score2,
	output logic [7:0] record
);

	logic [1:0] rnd;
	logic [1:0] ram_din;
	logic [1:0] ram_dout;
	logic [`LEN_W-1:0] len;
	logic [`LEN_W-1:0] idx;
	logic [`RAM_ADDR_W-1:0] ram_adr;
	logic ram_we;
	logic rst_scores;
	logic [7:0] score_atual;

	// placar, len e idx zeram nos dois resets (so o recorde ignora o rst_game)
	assign rst_scores = rst_all | rst_game;

	lfsr16 u_lfsr (
		.clk(clk),
		.rnd(rnd)
	);

`ifdef SIM_FIXED_COLORS
	assign ram_din = len[1:0];
`else
	assign ram_din = rnd;
`endif

	// ao sortear escreve em len, senao le em idx
	assign ram_adr = draw ? len[`RAM_ADDR_W-1:0]
				: idx[`RAM_ADDR_W-1:0];

	assign ram_we = draw && !full &&
			!seq_clr && !rst_scores;

	ram #(`RAM_ADDR_W, 2) u_ram (
		.clk(clk),
		.we(ram_we),
		.adr(ram_adr),
		.din(ram_din),
		.dout(ram_dout)
	);

	always_ff @(posedge clk or posedge rst_scores) begin
		if (rst_scores)
			len <= '0;
		else if (seq_clr)
			len <= '0;
		else if (draw && !full)
			len <= len + 1'b1;
	end

	always_ff @(posedge clk or posedge rst_scores) begin
		if (rst_scores)
			idx <= '0;
		else if (idx_clr)
			idx <= '0;
		else if (idx_inc && idx < len)
			idx <= idx + 1'b1;
	end

	assign cur_color = ram_dout;
	assign match = (key_color == cur_color);
	assign last = (len != 0) &&
			((idx + 1'b1) == len);

	assign full = (len == `MAX_LEN);

	bcd_counter2 u_score1 (
		.clk(clk),
		.rst(rst_scores),
		.inc(score_inc && !player),
		.score(score1)
	);

	bcd_counter2 u_score2 (
		.clk(clk),
		.rst(rst_scores),
		.inc(score_inc && player),
		.score(score2)
	);

	assign score_atual = player ? score2 : score1;

	always_ff @(posedge clk or posedge rst_all) begin
		if (rst_all)
			record <= 8'h00;
		else if (rec_chk && score_atual > record)
			record <= score_atual;
	end

	// empate (nenhum dos dois)
	assign p1_win = (score1 > score2);
	assign p2_win = (score2 > score1);

endmodule
