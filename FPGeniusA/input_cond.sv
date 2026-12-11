`include "genius_config.svh"

// sincroniza chaves e botoes, faz debounce e gera resets, run, borda e cor da tecla
module input_cond (
	input  logic       clk,
	input  logic [2:0] SW, // sw[0] liga, sw[1] reset, sw[2] inicio
	input  logic [3:0] KEY, // ativo em baixo, KEY[c] = cor c
	input  logic [3:0] BTN_EXT, // botoes externos, BTN_EXT[c] = cor c

	output logic       rst_all,
	output logic       rst_game,
	output logic       run,
	output logic       key_edge_any, // pulso ao apertar
	output logic [1:0] key_edge_color,
	output logic       key_held_any, // nivel (enquanto apertado)
	output logic [1:0] key_held_color
);
	logic [2:0] sw_req;
	logic [2:0] sw_meta, sw_sync;

	assign sw_req = {SW[2], (~SW[0] | SW[1]), ~SW[0]};

	always_ff @(posedge clk) begin
		sw_meta <= sw_req;
		sw_sync <= sw_meta;
	end

	assign rst_all  = sw_sync[0];
	assign rst_game = sw_sync[1];
	assign run      = sw_sync[2];

	localparam bit USE_DE2        = `USE_DE2_KEYS;
	localparam bit EXT_ACT_HIGH   = `EXT_BTN_ACTIVE_HIGH;
	localparam bit DEB_DE2        = `DEBOUNCE_DE2_KEYS;
	localparam bit DEB_EXT        = `DEBOUNCE_EXT_KEYS;

	// tick de 1 ms pros debounces
	logic [`DEB_DIV_W-1:0] deb_cnt;
	logic                  deb_tick;

	initial deb_cnt = '0;

	always_ff @(posedge clk)
		if (deb_cnt == `DEB_TICK_DIV - 1) deb_cnt <= '0;
		else                              deb_cnt <= deb_cnt + 1'b1;

	assign deb_tick = (deb_cnt == `DEB_TICK_DIV - 1);

	logic [3:0] key_meta, key_sync;
	logic [3:0] ext_meta, ext_sync;

	always_ff @(posedge clk) begin
		key_meta <= KEY;
		key_sync <= key_meta;
		ext_meta <= BTN_EXT;
		ext_sync <= ext_meta;
	end

	// 1 = apertado
	logic [3:0] de2_down_raw, ext_down_raw;
	logic [3:0] de2_down, ext_down;

	assign de2_down_raw = ~key_sync;
	assign ext_down_raw = EXT_ACT_HIGH ? ext_sync : ~ext_sync;

	key_debounce #(.N(4), .ENABLE(DEB_DE2)) u_deb_de2 (
		.clk (clk), .tick (deb_tick), .in (de2_down_raw), .out (de2_down)
	);

	key_debounce #(.N(4), .ENABLE(DEB_EXT)) u_deb_ext (
		.clk (clk), .tick (deb_tick), .in (ext_down_raw), .out (ext_down)
	);

	logic [3:0] key_down;
	logic [3:0] key_down_prev;
	logic [3:0] key_edge;

	assign key_down = ext_down | (USE_DE2 ? de2_down : 4'b0000);

	always_ff @(posedge clk)
		key_down_prev <= key_down;

	assign key_edge = key_down & ~key_down_prev;

	assign key_edge_any = |key_edge;
	assign key_held_any = |key_down;

	// prioridade pro menor indice se duas cores chegam juntas
	always_comb begin
		key_edge_color = `COLOR_GREEN;
		if      (key_edge[`COLOR_GREEN])  key_edge_color = `COLOR_GREEN;
		else if (key_edge[`COLOR_RED])    key_edge_color = `COLOR_RED;
		else if (key_edge[`COLOR_BLUE])   key_edge_color = `COLOR_BLUE;
		else if (key_edge[`COLOR_YELLOW]) key_edge_color = `COLOR_YELLOW;
	end

	always_comb begin
		key_held_color = `COLOR_GREEN;
		if      (key_down[`COLOR_GREEN])  key_held_color = `COLOR_GREEN;
		else if (key_down[`COLOR_RED])    key_held_color = `COLOR_RED;
		else if (key_down[`COLOR_BLUE])   key_held_color = `COLOR_BLUE;
		else if (key_down[`COLOR_YELLOW]) key_held_color = `COLOR_YELLOW;
	end

endmodule
