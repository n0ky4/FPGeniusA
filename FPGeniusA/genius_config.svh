`ifndef GENIUS_CONFIG_SVH
`define GENIUS_CONFIG_SVH

// [ajustes (pode mexer)]

// clock da placa
`define CLK_HZ          50_000_000

// passos por segundo, 1 passo = 0,25 s. todos os T_* contam em passos
`define STEPS_PER_SEC   4

// apresentacao da sequencia
// passos com o led aceso (e a nota tocando)
`define T_LED_ON        2

// passos apagado entre uma cor e outra
`define T_LED_OFF       1

// feedback do acerto
// passos com led e nota da ultima cor (o clique cai no meio de um passo, entao dura um pouco mais)
`define T_OK_ON         2

// silencio antes da proxima sequencia
`define T_OK_OFF        1

// bips de fim de vez
`define N_END_BEEPS     3

// duracao de cada bip
`define T_BEEP_ON       1

// silencio entre os bips (e antes do primeiro)
`define T_BEEP_OFF      1

// nota dos bips, verde eh a mais grave
`define END_TONE_SEL    `COLOR_GREEN

// preparacao antes da vez de cada jogador
// passos de preparacao (ledg piscando), 12 = 3 s
`define T_PREP          12

// duracao do bip que avisa o inicio
`define T_GO_BEEP       1

// nota do bip de inicio, amarelo eh a mais aguda
`define GO_TONE_SEL     `COLOR_YELLOW

// cores e notas
// codigo das cores, nao troca a ordem
`define COLOR_GREEN     2'd0
`define COLOR_RED       2'd1
`define COLOR_BLUE      2'd2
`define COLOR_YELLOW    2'd3

// frequencia de cada nota em hz
`define NOTE_GREEN      392     // sol grave
`define NOTE_RED        523     // do
`define NOTE_BLUE       659     // mi
`define NOTE_YELLOW     784     // sol agudo

// sequencia e sorteio
// bits de endereco da ram (5 bits = 32 cores)
`define RAM_ADDR_W      5

// semente do lfsr, nunca pode ser 0
`define LFSR_SEED       16'hACE1

// botoes e debounce
// 1 = as keys da de2 funcionam, 0 = so os botoes externos
`define USE_DE2_KEYS          1

// polaridade dos botoes externos -> 1 = ativo em alto, 0 = ativo em baixo
`define EXT_BTN_ACTIVE_HIGH   0

// liga/desliga o debounce de cada grupo de botoes
`define DEBOUNCE_DE2_KEYS     1
`define DEBOUNCE_EXT_KEYS     1

// janela do debounce em ms (de 1 a 255)
`define DEBOUNCE_MS           20

// musica de fim de jogo
// 1 = toca a musica, 0 = sem musica
`define MUSIC_ENABLE          1

// passos de espera entre o ultimo bip do j2 e a musica (8 = 2 s, 0 = sem espera)
`define T_MUSIC_WAIT          8

// modos de simulacao, so pra simular (deixa comentado na placa)
// sim_fast -> passo de 4 ciclos de clock em vez de 12,5 milhoes
// sim_fixed_colors -> cores fixas 0,1,2,3,0,... em vez de sorteio
// `define SIM_FAST
// `define SIM_FIXED_COLORS

// [derivados (nao mexe)]

// tamanho maximo da sequencia
`define MAX_LEN         (1 << `RAM_ADDR_W)

// bits do contador de tamanho (1 a mais que o endereco pra caber MAX_LEN)
`define LEN_W           (`RAM_ADDR_W + 1)

// ciclos de clock por passo e por meio periodo de cada nota
`ifdef SIM_FAST
	`define STEP_DIV      4
	`define HALF_GREEN    2
	`define HALF_RED      3
	`define HALF_BLUE     4
	`define HALF_YELLOW   5
`else
	`define STEP_DIV      (`CLK_HZ / `STEPS_PER_SEC)
	`define HALF_GREEN    (`CLK_HZ / (2 * `NOTE_GREEN))
	`define HALF_RED      (`CLK_HZ / (2 * `NOTE_RED))
	`define HALF_BLUE     (`CLK_HZ / (2 * `NOTE_BLUE))
	`define HALF_YELLOW   (`CLK_HZ / (2 * `NOTE_YELLOW))
`endif

// largura dos contadores do clock_div (com folga)
`define STEP_DIV_W      26
`define HALF_W          20

// debounce -> ciclos por tick de 1 ms, ticks seguidos pra aceitar a mudanca e bits do contador
`ifdef SIM_FAST
	`define DEB_TICK_DIV  2
	`define DEB_TICKS     2
`else
	`define DEB_TICK_DIV  (`CLK_HZ / 1000)
	`define DEB_TICKS     `DEBOUNCE_MS
`endif
`define DEB_DIV_W       16

// musica -> ciclos por ms, bits do prescaler e codigo de cada musica
`ifdef SIM_FAST
	`define MUS_CLKS_PER_MS  4
`else
	`define MUS_CLKS_PER_MS  (`CLK_HZ / 1000)
`endif
`define MUS_MS_W          16
`define MUS_SONG_J1       2'd0
`define MUS_SONG_J2       2'd1
`define MUS_SONG_EMPATE   2'd2

`endif
