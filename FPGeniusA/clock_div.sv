`include "genius_config.svh"

// gera os ticks de passo e de 1 s (pulsos de 1 ciclo) e as ondas das notas
module clock_div (
	input  logic       clk, rst,
	input  logic       run, // 0 pausa, os passos congelam
	input  logic       clr, // recomeca a contagem dos passos
	output logic       tick_step,
	output logic       tick_1hz,
	output logic [3:0] note
);

	localparam STEP_LAST  = (`STEP_DIV) - 1;
	localparam PHASE_LAST = (`STEPS_PER_SEC) - 1;

	// contador do passo, so anda com run
	logic [`STEP_DIV_W-1:0] step_cnt;
	logic                   step_end;

	assign step_end  = (step_cnt == STEP_LAST);

	// & ~clr pro clr nao soltar tick junto
	assign tick_step = run & ~clr & step_end;

	always_ff @(posedge clk or posedge rst)
		if      (rst)       step_cnt <= '0;
		else if (clr)       step_cnt <= '0;
		else if (run)
			if (step_end)   step_cnt <= '0;
			else            step_cnt <= step_cnt + 1'b1;

	// conta os passos de cada segundo
	localparam PHASE_W = ($clog2(`STEPS_PER_SEC) < 1) ? 1 : $clog2(`STEPS_PER_SEC);

	logic [PHASE_W-1:0] phase;
	logic               phase_end;

	assign phase_end = (phase == PHASE_LAST);
	assign tick_1hz  = tick_step & phase_end;

	always_ff @(posedge clk or posedge rst)
		if      (rst)        phase <= '0;
		else if (clr)        phase <= '0;
		else if (tick_step)
			if (phase_end)   phase <= '0;
			else             phase <= phase + 1'b1;

	localparam HALF_LAST_GREEN  = (`HALF_GREEN)  - 1;
	localparam HALF_LAST_RED    = (`HALF_RED)    - 1;
	localparam HALF_LAST_BLUE   = (`HALF_BLUE)   - 1;
	localparam HALF_LAST_YELLOW = (`HALF_YELLOW) - 1;

	logic [`HALF_W-1:0] cnt_green, cnt_red, cnt_blue, cnt_yellow;
	logic               wave_green, wave_red, wave_blue, wave_yellow;

	always_ff @(posedge clk)
		if (cnt_green == HALF_LAST_GREEN) begin
			cnt_green   <= '0;
			wave_green  <= ~wave_green;
		end else
			cnt_green   <= cnt_green + 1'b1;

	always_ff @(posedge clk)
		if (cnt_red == HALF_LAST_RED) begin
			cnt_red     <= '0;
			wave_red    <= ~wave_red;
		end else
			cnt_red     <= cnt_red + 1'b1;

	always_ff @(posedge clk)
		if (cnt_blue == HALF_LAST_BLUE) begin
			cnt_blue    <= '0;
			wave_blue   <= ~wave_blue;
		end else
			cnt_blue    <= cnt_blue + 1'b1;

	always_ff @(posedge clk)
		if (cnt_yellow == HALF_LAST_YELLOW) begin
			cnt_yellow  <= '0;
			wave_yellow <= ~wave_yellow;
		end else
			cnt_yellow  <= cnt_yellow + 1'b1;

	assign note[`COLOR_GREEN]  = wave_green;
	assign note[`COLOR_RED]    = wave_red;
	assign note[`COLOR_BLUE]   = wave_blue;
	assign note[`COLOR_YELLOW] = wave_yellow;

endmodule
