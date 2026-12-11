`include "genius_config.svh"

// top do jogo
module genius (
	input  logic       clk,

	input  logic       chave_liga,
	input  logic       chave_reset,
	input  logic       chave_inicio,

	// ativos em baixo
	input  logic       botao_verde,
	input  logic       botao_vermelho,
	input  logic       botao_azul,
	input  logic       botao_amarelo,

	// botoes externos, polaridade no config
	input  logic       botao_ext_verde,
	input  logic       botao_ext_vermelho,
	input  logic       botao_ext_azul,
	input  logic       botao_ext_amarelo,

	output logic [6:0] display_cronometro_dezena,
	output logic [6:0] display_cronometro_unidade,
	output logic [6:0] display_recorde_dezena,
	output logic [6:0] display_recorde_unidade,
	output logic [6:0] display_j2_dezena,
	output logic [6:0] display_j2_unidade,
	output logic [6:0] display_j1_dezena,
	output logic [6:0] display_j1_unidade,

	output logic       led_vez_j1,
	output logic       led_vez_j2,
	output logic       led_vencedor_j1,
	output logic       led_vencedor_j2,

	output logic       led_verde,
	output logic       led_vermelho,
	output logic       led_azul,
	output logic       led_amarelo,
	output logic       buzzer
);
	// o io_time recebe tudo agrupado, bit c = cor c
	logic [2:0] chaves;
	logic [3:0] botoes;
	logic [3:0] botoes_ext;

	assign chaves = {chave_inicio, chave_reset, chave_liga};
	assign botoes = {botao_amarelo, botao_azul, botao_vermelho, botao_verde};
	assign botoes_ext = {botao_ext_amarelo, botao_ext_azul, botao_ext_vermelho, botao_ext_verde};

	// io_time
	logic        rst_all, rst_game, run;
	logic        key_edge_any, key_held_any;
	logic [1:0]  key_edge_color, key_held_color;
	logic        tick_step, time_zero;
	logic [3:0]  note;
	logic [55:0] hex_flat;

	// game_data
	logic        match, last, full;
	logic [1:0]  cur_color;
	logic        p1_win, p2_win;
	logic [7:0]  score1, score2, record;

	// fsm e buzzer
	logic        draw, seq_clr, idx_clr, idx_inc, score_inc, rec_chk;
	logic        ev_end_turn, ev_go, tm_clr, tm_en;
	logic        player, show_on, in_input, end_game;
	logic [1:0]  ledg;
	logic        busy;
	logic        end_game_q;
	logic [1:0]  ev_win;
	logic        ev_tie;

	io_time u_io (
		.clk            (clk),
		.SW             (chaves),
		.KEY            (botoes),
		.BTN_EXT        (botoes_ext),
		.tm_clr         (tm_clr),
		.tm_en          (tm_en),
		.score1         (score1),
		.score2         (score2),
		.record         (record),
		.rst_all        (rst_all),
		.rst_game       (rst_game),
		.run            (run),
		.key_edge_any   (key_edge_any),
		.key_edge_color (key_edge_color),
		.key_held_any   (key_held_any),
		.key_held_color (key_held_color),
		.tick_step      (tick_step),
		.note           (note),
		.time_zero      (time_zero),
		.hex_flat       (hex_flat)
	);

	// hex_flat = {HEX7, ..., HEX0}
	assign {display_cronometro_dezena, display_cronometro_unidade,
	        display_recorde_dezena,    display_recorde_unidade,
	        display_j2_dezena,         display_j2_unidade,
	        display_j1_dezena,         display_j1_unidade} = hex_flat;

	game_data u_data (
		.clk       (clk),
		.rst_all   (rst_all),
		.rst_game  (rst_game),
		.draw      (draw),
		.seq_clr   (seq_clr),
		.idx_clr   (idx_clr),
		.idx_inc   (idx_inc),
		.score_inc (score_inc),
		.rec_chk   (rec_chk),
		.player    (player),
		.key_color (key_edge_color),
		.match     (match),
		.last      (last),
		.full      (full),
		.cur_color (cur_color),
		.p1_win    (p1_win),
		.p2_win    (p2_win),
		.score1    (score1),
		.score2    (score2),
		.record    (record)
	);

	game_fsm u_fsm (
		.clk          (clk),
		.rst          (rst_game),
		.run          (run),
		.tick_step    (tick_step),
		.time_zero    (time_zero),
		.key_edge_any (key_edge_any),
		.match        (match),
		.last         (last),
		.full         (full),
		.busy         (busy),
		.draw         (draw),
		.seq_clr      (seq_clr),
		.idx_clr      (idx_clr),
		.idx_inc      (idx_inc),
		.score_inc    (score_inc),
		.rec_chk      (rec_chk),
		.ev_end_turn  (ev_end_turn),
		.ev_go        (ev_go),
		.tm_clr       (tm_clr),
		.tm_en        (tm_en),
		.player       (player),
		.show_on      (show_on),
		.in_input     (in_input),
		.end_game     (end_game),
		.ledg         (ledg)
	);

	// o led e a nota da cor acendem juntos
	logic       color_on;
	logic [1:0] color;

	assign color_on = show_on | (in_input & key_held_any);
	assign color    = show_on ? cur_color : key_held_color;

	buzzer u_buzzer (
		.clk         (clk),
		.rst         (rst_game),
		.run         (run),
		.tick_step   (tick_step),
		.note        (note),
		.color_on    (color_on),
		.color       (color),
		.ev_end_turn (ev_end_turn),
		.ev_go       (ev_go),
		.ev_win      (ev_win),
		.ev_tie      (ev_tie),
		.menu_on     (1'b0),
		.busy        (busy),
		.out         (buzzer)
	);

	// pedido da musica
	always_ff @(posedge clk or posedge rst_game)
		if (rst_game) end_game_q <= 1'b0;
		else          end_game_q <= end_game;

	logic end_game_rise;
	assign end_game_rise = end_game & ~end_game_q;
	assign ev_win = {2{end_game_rise}} & {p2_win, p1_win};
	assign ev_tie = end_game_rise & ~p1_win & ~p2_win;

	assign led_verde    = color_on & (color == `COLOR_GREEN);
	assign led_vermelho = color_on & (color == `COLOR_RED);
	assign led_azul     = color_on & (color == `COLOR_BLUE);
	assign led_amarelo  = color_on & (color == `COLOR_YELLOW);

	assign led_vez_j1 = ledg[0];
	assign led_vez_j2 = ledg[1];

	// empate (os dois apagados)
	assign led_vencedor_j1 = end_game & p1_win;
	assign led_vencedor_j2 = end_game & p2_win;

endmodule
