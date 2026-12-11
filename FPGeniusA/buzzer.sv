`include "genius_config.svh"

// buzzer passivo
module buzzer (
	input  logic       clk, rst,
	input  logic       run,
	input  logic       tick_step,
	input  logic [3:0] note, // ondas das 4 notas

	input  logic       color_on, // toca note[color]
	input  logic [1:0] color,
	input  logic       ev_end_turn, // beep de fim de vez
	input  logic       ev_go, // beep de inicio

	input  logic [1:0] ev_win, // musica do vencedor (0 = j1, 1 = j2)
	input  logic       ev_tie, // musica do empate

	input  logic       menu_on, // reservado (nao faz nada ainda)

	output logic       busy, // 1 enquanto toca beep ou musica
	output logic       out
);

	// larguras dos contadores a partir do config
	localparam HOLD_AB   = (`T_BEEP_ON > `T_BEEP_OFF) ? `T_BEEP_ON : `T_BEEP_OFF;
	localparam HOLD_MAX  = (HOLD_AB > `T_GO_BEEP)     ? HOLD_AB    : `T_GO_BEEP;
	localparam HOLD_W    = ($clog2(HOLD_MAX + 1) < 1)      ? 1 : $clog2(HOLD_MAX + 1);
	localparam BEEPS_W   = ($clog2(`N_END_BEEPS + 1) < 1)  ? 1 : $clog2(`N_END_BEEPS + 1);

	localparam logic [HOLD_W-1:0]  LD_BEEP_ON  = `T_BEEP_ON;
	localparam logic [HOLD_W-1:0]  LD_BEEP_OFF = `T_BEEP_OFF;
	localparam logic [HOLD_W-1:0]  LD_GO_BEEP  = `T_GO_BEEP;
	localparam logic [BEEPS_W-1:0] LD_N_BEEPS  = `N_END_BEEPS;

	typedef enum logic [1:0] {Q_IDLE = 2'd0, Q_END = 2'd1, Q_GO = 2'd2} mode_t;

	mode_t              mode;
	logic               tone_on; // 1 = dentro de um bip, 0 = dentro de um silencio
	logic [HOLD_W-1:0]  hold; // passos que faltam do bip/silencio atual
	logic [BEEPS_W-1:0] beeps_left;

	always_ff @(posedge clk or posedge rst)
		if (rst) begin
			mode       <= Q_IDLE;
			tone_on    <= 1'b0;
			hold       <= '0;
			beeps_left <= '0;
		end
		else case (mode)

			Q_IDLE:
				if (ev_end_turn) begin
					mode       <= Q_END;
					tone_on    <= 1'b0; // comeca pelo silencio
					hold       <= LD_BEEP_OFF;
					beeps_left <= LD_N_BEEPS;
				end
				else if (ev_go) begin
					mode       <= Q_GO;
					hold       <= LD_GO_BEEP;
				end

			Q_END:
				if (tick_step) begin
					if (hold <= 1) begin
						if (!tone_on) begin // acabou o silencio, comeca um beep
							tone_on <= 1'b1;
							hold    <= LD_BEEP_ON;
						end
						else if (beeps_left <= 1) begin // acabou o ultimo beep
							mode       <= Q_IDLE;
							tone_on    <= 1'b0;
							beeps_left <= '0;
						end
						else begin // silencio entre bips
							tone_on    <= 1'b0;
							hold       <= LD_BEEP_OFF;
							beeps_left <= beeps_left - 1'b1;
						end
					end
					else
						hold <= hold - 1'b1;
				end

			Q_GO:
				if (tick_step) begin
					if (hold <= 1) mode <= Q_IDLE;
					else           hold <= hold - 1'b1;
				end

			default: mode <= Q_IDLE;
		endcase

	// musica do fim de jogo
	localparam bit MUSIC_EN = `MUSIC_ENABLE;

	logic        mus_start, mus_busy, mus_tone_en, mus_tone;
	logic [1:0]  mus_song_in, mus_song;
	logic [9:0]  mus_addr;
	logic [42:0] mus_data;
	logic [18:0] mus_hp;

	assign mus_start   = MUSIC_EN & (ev_win[0] | ev_win[1] | ev_tie);
	assign mus_song_in = ev_win[0] ? `MUS_SONG_J1 :
	                     ev_win[1] ? `MUS_SONG_J2 : `MUS_SONG_EMPATE;

	music_player u_music (
		.clk (clk), .rst (rst), .run (run),
		.start       (mus_start),
		.song_in     (mus_song_in),
		.song        (mus_song),
		.rom_addr    (mus_addr),
		.rom_data    (mus_data),
		.tone_enable (mus_tone_en),
		.half_period (mus_hp),
		.busy        (mus_busy)
	);

	music_rom u_music_rom (.clk (clk), .song (mus_song), .addr (mus_addr), .data (mus_data));

	tone_gen u_tone (.clk (clk), .rst (rst), .enable (mus_tone_en),
	                 .half_period (mus_hp), .tone (mus_tone));

	assign busy = (mode != Q_IDLE) | mus_busy;

	// beep e musica tem prioridade sobre a nota da cor
	logic wave;

	always_comb begin
		wave = 1'b0;
		case (mode)
			Q_END:   wave = tone_on & note[`END_TONE_SEL];
			Q_GO:    wave = note[`GO_TONE_SEL];
			default: if (mus_busy)      wave = mus_tone;
			         else if (color_on) wave = note[color];
		endcase
	end

	assign out = run & wave;

endmodule
