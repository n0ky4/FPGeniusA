// liga os pinos da de2 no genius.sv
module genius_top (
	input  logic        CLOCK_50,
	input  logic [2:0]  SW,
	input  logic [3:0]  KEY,
	output logic [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7,
	output logic [8:0]  LEDG,
	output logic [17:0] LEDR,
	inout  wire  [35:0] GPIO_0
);

	logic led_verde, led_vermelho, led_azul, led_amarelo, buzzer;

	genius u_genius (
		.clk                        (CLOCK_50),

		.chave_liga                 (SW[0]),
		.chave_reset                (SW[1]),
		.chave_inicio               (SW[2]),

		.botao_verde                (KEY[0]),
		.botao_vermelho             (KEY[1]),
		.botao_azul                 (KEY[2]),
		.botao_amarelo              (KEY[3]),

		.botao_ext_verde            (GPIO_0[23]),
		.botao_ext_vermelho         (GPIO_0[17]),
		.botao_ext_azul             (GPIO_0[21]),
		.botao_ext_amarelo          (GPIO_0[19]),

		.display_cronometro_dezena  (HEX7),
		.display_cronometro_unidade (HEX6),
		.display_recorde_dezena     (HEX5),
		.display_recorde_unidade    (HEX4),
		.display_j2_dezena          (HEX3),
		.display_j2_unidade         (HEX2),
		.display_j1_dezena          (HEX1),
		.display_j1_unidade         (HEX0),

		.led_vez_j1                 (LEDG[0]),
		.led_vez_j2                 (LEDG[1]),
		.led_vencedor_j1            (LEDR[0]),
		.led_vencedor_j2            (LEDR[1]),

		.led_verde                  (led_verde),
		.led_vermelho               (led_vermelho),
		.led_azul                   (led_azul),
		.led_amarelo                (led_amarelo),
		.buzzer                     (buzzer)
	);

	// leds da placa que nao usa ficam apagados
	assign LEDG[8:2]  = '0;
	assign LEDR[17:2] = '0;

	// leds de cor e buzzer
	assign GPIO_0[0] = led_amarelo;
	assign GPIO_0[1] = led_verde;
	assign GPIO_0[2] = led_vermelho;
	assign GPIO_0[3] = led_azul;
	assign GPIO_0[6] = buzzer;

	// alta impedancia nos botoes externos (sao entradas) 
	assign GPIO_0[23] = 'z;
	assign GPIO_0[17] = 'z;
	assign GPIO_0[21] = 'z;
	assign GPIO_0[19] = 'z;

endmodule
