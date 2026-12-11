`include "genius_config.svh"

// entradas, tempo, cronometro e displays (so liga os submodulos)
module io_time (
	input  logic        clk,
	input  logic [2:0]  SW,
	input  logic [3:0]  KEY,
	input  logic [3:0]  BTN_EXT, // botoes externos, polaridade no config

	input  logic        tm_clr, // pulso: cronometro := 60
	input  logic        tm_en, // 1 = cronometro pode contar

	input  logic [7:0]  score1, score2, record, // bcd {dezena, unidade}

	output logic        rst_all, rst_game,
	output logic        run,
	output logic        key_edge_any,
	output logic [1:0]  key_edge_color,
	output logic        key_held_any,
	output logic [1:0]  key_held_color,

	output logic        tick_step,
	output logic [3:0]  note,
	output logic        time_zero,

	output logic [55:0] hex_flat // {HEX7, ..., HEX0}
);

	logic       tick_1hz;
	logic [3:0] tm_tens, tm_units;

	input_cond u_input (
		.clk            (clk),
		.SW             (SW),
		.KEY            (KEY),
		.BTN_EXT        (BTN_EXT),
		.rst_all        (rst_all),
		.rst_game       (rst_game),
		.run            (run),
		.key_edge_any   (key_edge_any),
		.key_edge_color (key_edge_color),
		.key_held_any   (key_held_any),
		.key_held_color (key_held_color)
	);

	clock_div u_div (
		.clk       (clk),
		.rst       (rst_game),
		.run       (run),
		.clr       (tm_clr),
		.tick_step (tick_step),
		.tick_1hz  (tick_1hz),
		.note      (note)
	);

	timer60 u_timer (
		.clk      (clk),
		.rst      (rst_game),
		.load     (tm_clr),
		.en       (tm_en),
		.tick_1hz (tick_1hz),
		.tens     (tm_tens),
		.units    (tm_units),
		.zero     (time_zero)
	);

	display_driver u_disp (
		.rst_all  (rst_all),
		.tm_tens  (tm_tens),
		.tm_units (tm_units),
		.record   (record),
		.score2   (score2),
		.score1   (score1),
		.hex_flat (hex_flat)
	);

endmodule
