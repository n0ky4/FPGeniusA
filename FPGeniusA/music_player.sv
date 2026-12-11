`include "genius_config.svh"

// toca uma musica da rom uma vez so -> le a nota, toca, espera a pausa e vai pra proxima
// palavra da rom: {meio periodo, duracao ms, pausa ms}, palavra zero = fim
module music_player #(
	parameter int ADDR_W = 10,
	parameter int HP_W   = 19,
	parameter int DUR_W  = 12,
	parameter int GAP_W  = 12
) (
	input  logic                           clk, rst,
	input  logic                           run, // 0 = pausa, continua do mesmo ponto
	input  logic                           start,
	input  logic [1:0]                     song_in,

	output logic [1:0]                     song,
	output logic [ADDR_W-1:0]              rom_addr,
	input  logic [HP_W+DUR_W+GAP_W-1:0]    rom_data,

	output logic                           tone_enable,
	output logic [HP_W-1:0]                half_period,
	output logic                           busy
);

	typedef enum logic [2:0] {M_IDLE, M_FETCH, M_LATCH, M_NOTE, M_GAP, M_NEXT} state_t;
	state_t state;

	logic [DUR_W-1:0]        dur_left;
	logic [GAP_W-1:0]        gap_left;
	logic [`MUS_MS_W-1:0]    ms_cnt;
	logic [HP_W-1:0]         hp_reg;

	logic [HP_W-1:0]  rom_hp;
	logic [DUR_W-1:0] rom_dur;
	logic [GAP_W-1:0] rom_gap;
	assign rom_hp  = rom_data[HP_W+DUR_W+GAP_W-1 : DUR_W+GAP_W];
	assign rom_dur = rom_data[DUR_W+GAP_W-1 : GAP_W];
	assign rom_gap = rom_data[GAP_W-1 : 0];

	logic in_wait, counting, ms_tick;
	assign in_wait  = (state == M_NOTE && dur_left != 0) ||
	                  (state == M_GAP  && gap_left != 0);
	assign counting = run && in_wait;
	assign ms_tick  = counting && (ms_cnt == `MUS_CLKS_PER_MS - 1);

	always_ff @(posedge clk or posedge rst)
		if (rst) begin
			state    <= M_IDLE;
			song     <= '0;
			rom_addr <= '0;
			dur_left <= '0;
			gap_left <= '0;
			hp_reg   <= '0;
			ms_cnt   <= '0;
		end
		else begin
			if (!in_wait || ms_tick) ms_cnt <= '0;
			else if (run)            ms_cnt <= ms_cnt + 1'b1;

			if (state == M_IDLE) begin
				if (start) begin // vale mesmo com run = 0
					song     <= song_in;
					rom_addr <= '0;
					state    <= M_FETCH;
				end
			end
			else if (run) case (state)

				M_FETCH: state <= M_LATCH; // rom tem leitura sincrona, espera 1 ciclo

				M_LATCH:
					if (rom_data == '0) begin // fim da musica
						state    <= M_IDLE;
						rom_addr <= '0;
					end
					else begin
						hp_reg   <= rom_hp;
						dur_left <= rom_dur;
						gap_left <= rom_gap;
						state    <= M_NOTE;
					end

				M_NOTE:
					if (dur_left == 0) state    <= M_GAP;
					else if (ms_tick)  dur_left <= dur_left - 1'b1;

				M_GAP:
					if (gap_left == 0) state    <= M_NEXT;
					else if (ms_tick)  gap_left <= gap_left - 1'b1;

				M_NEXT: begin
					rom_addr <= rom_addr + 1'b1;
					state    <= M_FETCH;
				end

				default: state <= M_IDLE;
			endcase
		end

	assign tone_enable = (state == M_NOTE);
	assign half_period = hp_reg;
	assign busy        = (state != M_IDLE);

endmodule
