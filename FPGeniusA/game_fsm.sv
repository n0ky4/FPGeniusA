`include "genius_config.svh"

// fsm central do jogo -> vezes, sequencia, pausa e fim de jogo
module game_fsm (
	input  logic       clk,
	input  logic       rst,
	input  logic       run, tick_step, time_zero,
	input  logic       key_edge_any,
	input  logic       match, last, full,
	input  logic       busy,

	// pulsos de comando (ja multiplicados por run)
	output logic       draw, seq_clr, idx_clr, idx_inc, score_inc, rec_chk, ev_end_turn, ev_go,
	output logic       tm_clr,

	// niveis
	output logic       tm_en,
	output logic       player, // 0 = j1, 1 = j2
	output logic       show_on,
	output logic       in_input,
	output logic       end_game,
	output logic [1:0] ledg
);

	typedef enum logic [3:0] {
		S_IDLE    = 4'd0, // espera o inicio
		S_NEWTURN = 4'd1, // cronometro := 60 e sequencia vazia
		S_READY   = 4'd2, // preparacao, ledg piscando
		S_GO      = 4'd3, // beep de inicio
		S_DRAW    = 4'd4, // sorteia uma cor
		S_ALIGN   = 4'd5, // espera o proximo passo
		S_ON      = 4'd6, // led aceso
		S_OFF     = 4'd7, // led apagado
		S_INPUT   = 4'd8, // jogador digita
		S_OK      = 4'd9, // confere se a ram encheu
		S_ENDCHK  = 4'd10, // fim da vez, recorde e beeps
		S_BEEP    = 4'd11, // espera os beeps
		S_ENDGAME = 4'd12, // fim da partida, so sai com reset
		S_OKON    = 4'd13, // acertou, led e nota da ultima cor
		S_OKOFF   = 4'd14, // silencio antes da proxima sequencia
		S_MWAIT   = 4'd15 // espera antes da musica
	} state_t;

	state_t state, next;

	// largura do hold calculada pelo maior tempo usado
	localparam HOLD_AB  = (`T_LED_ON > `T_LED_OFF) ? `T_LED_ON : `T_LED_OFF;
	localparam HOLD_OK  = (`T_OK_ON + 1 > `T_OK_OFF) ? `T_OK_ON + 1 : `T_OK_OFF;
	localparam HOLD_AC  = (HOLD_AB > HOLD_OK)      ? HOLD_AB   : HOLD_OK;
	localparam HOLD_AD  = (HOLD_AC > `T_PREP)      ? HOLD_AC   : `T_PREP;
	localparam HOLD_MAX = (HOLD_AD > `T_MUSIC_WAIT) ? HOLD_AD  : `T_MUSIC_WAIT;
	localparam HOLD_W   = ($clog2(HOLD_MAX + 1) < 1) ? 1 : $clog2(HOLD_MAX + 1);

	localparam logic [HOLD_W-1:0] LD_PREP = `T_PREP;
	localparam logic [HOLD_W-1:0] LD_ON   = `T_LED_ON;
	localparam logic [HOLD_W-1:0] LD_OFF  = `T_LED_OFF;
	localparam logic [HOLD_W-1:0] LD_OKON = `T_OK_ON + 1; // +1 porque o clique cai no meio de um passo
	localparam logic [HOLD_W-1:0] LD_OKOFF= `T_OK_OFF;
	localparam logic [HOLD_W-1:0] LD_MWAIT= `T_MUSIC_WAIT;
	localparam bit                MWAIT_SKIP = (`T_MUSIC_WAIT == 0);

	logic [HOLD_W-1:0] hold, hold_next; // passos que faltam na fase
	logic              blink, blink_next; // pisca do ledg na preparacao
	logic              player_next;

	// registradores, so andam com run (pausa congela tudo)
	always_ff @(posedge clk or posedge rst)
		if (rst) begin
			state  <= S_IDLE;
			hold   <= '0;
			blink  <= 1'b1;
			player <= 1'b0;
		end
		else if (run) begin
			state  <= next;
			hold   <= hold_next;
			blink  <= blink_next;
			player <= player_next;
		end

	// proximo estado e pulsos antes de multiplicar por run
	logic r_draw, r_seq_clr, r_idx_clr, r_idx_inc, r_score_inc;
	logic r_rec_chk, r_ev_end_turn, r_ev_go, r_tm_clr;

	always_comb begin
		// padroes pra nao dar latch
		next        = state;
		hold_next   = hold;
		blink_next  = blink;
		player_next = player;

		r_draw = 1'b0;  r_seq_clr = 1'b0;  r_idx_clr = 1'b0;  r_idx_inc = 1'b0;
		r_score_inc = 1'b0;  r_rec_chk = 1'b0;  r_ev_end_turn = 1'b0;
		r_ev_go = 1'b0;  r_tm_clr = 1'b0;

		case (state)

			S_IDLE:
				if (run) next = S_NEWTURN;

			S_NEWTURN: begin
				r_tm_clr   = 1'b1;
				r_seq_clr  = 1'b1;
				hold_next  = LD_PREP;
				blink_next = 1'b1;
				next       = S_READY;
			end

			S_READY:
				if (tick_step) begin
					blink_next = ~blink;
					if (hold <= 1) begin // ultimo passo, beep de inicio
						r_ev_go = 1'b1;
						next    = S_GO;
					end
					else
						hold_next = hold - 1'b1;
				end

			S_GO:
				if (!busy) begin // beep acabou, comeca o cronometro
					r_tm_clr = 1'b1;
					next     = S_DRAW;
				end

			S_DRAW: begin
				r_draw    = 1'b1;
				r_idx_clr = 1'b1;
				next      = S_ALIGN;
			end

			S_ALIGN:
				if (time_zero)
					next = S_ENDCHK;
				else if (tick_step) begin
					hold_next = LD_ON;
					next      = S_ON;
				end

			S_ON:
				if (time_zero)
					next = S_ENDCHK;
				else if (tick_step) begin
					if (hold <= 1) begin
						hold_next = LD_OFF;
						next      = S_OFF;
					end
					else
						hold_next = hold - 1'b1;
				end

			S_OFF:
				if (time_zero)
					next = S_ENDCHK;
				else if (tick_step) begin
					if (hold <= 1) begin
						if (last) begin // mostrou tudo, vez do jogador
							r_idx_clr = 1'b1;
							next      = S_INPUT;
						end
						else begin // proxima cor
							r_idx_inc = 1'b1;
							hold_next = LD_ON;
							next      = S_ON;
						end
					end
					else
						hold_next = hold - 1'b1;
				end

			// unico estado que le os botoes
			S_INPUT:
				if (time_zero)
					next = S_ENDCHK; // tempo acabou tem prioridade
				else if (key_edge_any) begin
					if (!match)
						next = S_ENDCHK;
					else if (last) begin // acertou a sequencia toda, ponto na hora
						r_score_inc = 1'b1;
						hold_next   = LD_OKON;
						next        = S_OKON;
					end
					else
						r_idx_inc = 1'b1;
				end

			// aqui nao checa time_zero, o jogador acertou dentro do tempo
			// (se acabar nessa pausa o S_ALIGN encerra a vez depois)
			S_OKON:
				if (tick_step) begin
					if (hold <= 1) begin
						hold_next = LD_OKOFF;
						next      = S_OKOFF;
					end
					else
						hold_next = hold - 1'b1;
				end

			S_OKOFF:
				if (tick_step) begin
					if (hold <= 1)
						next = S_OK;
					else
						hold_next = hold - 1'b1;
				end

			S_OK:
				if (full) next = S_ENDCHK;
				else      next = S_DRAW;

			S_ENDCHK: begin
				r_rec_chk     = 1'b1;
				r_ev_end_turn = 1'b1;
				next          = S_BEEP;
			end

			S_BEEP:
				if (!busy) begin
					if (player) begin // era o j2, acabou a partida
						if (MWAIT_SKIP)
							next = S_ENDGAME;
						else begin
							hold_next = LD_MWAIT;
							next      = S_MWAIT;
						end
					end
					else begin // era o j1, passa pro j2
						player_next = 1'b1;
						next        = S_NEWTURN;
					end
				end

			S_MWAIT:
				if (tick_step) begin
					if (hold <= 1)
						next = S_ENDGAME;
					else
						hold_next = hold - 1'b1;
				end

			S_ENDGAME:
				next = S_ENDGAME;

			default:
				next = S_IDLE;
		endcase
	end

	assign draw        = r_draw        & run;
	assign seq_clr     = r_seq_clr     & run;
	assign idx_clr     = r_idx_clr     & run;
	assign idx_inc     = r_idx_inc     & run;
	assign score_inc   = r_score_inc   & run;
	assign rec_chk     = r_rec_chk     & run;
	assign ev_end_turn = r_ev_end_turn & run;
	assign ev_go       = r_ev_go       & run;
	assign tm_clr      = r_tm_clr      & run;

	// saidas de nivel
	logic [1:0] ledg_player;
	assign ledg_player = player ? 2'b10 : 2'b01;

	always_comb begin
		tm_en    = 1'b0;
		show_on  = 1'b0;
		in_input = 1'b0;
		end_game = 1'b0;
		ledg     = 2'b00;

		case (state)
			S_NEWTURN,
			S_READY:   ledg = blink ? ledg_player : 2'b00;

			S_GO,
			S_ENDCHK,
			S_BEEP:    ledg = ledg_player;

			// cronometro so conta de S_DRAW ate S_OK
			S_DRAW,
			S_ALIGN,
			S_OFF,
			S_OKOFF,
			S_OK: begin
				tm_en = 1'b1;
				ledg  = ledg_player;
			end

			// no S_OKON o cur_color ainda eh a cor que o jogador apertou
			S_ON,
			S_OKON: begin
				tm_en   = 1'b1;
				show_on = 1'b1;
				ledg    = ledg_player;
			end

			S_INPUT: begin
				tm_en    = 1'b1;
				in_input = 1'b1;
				ledg     = ledg_player;
			end

			S_ENDGAME: end_game = 1'b1;

			default: ;
		endcase
	end

endmodule
