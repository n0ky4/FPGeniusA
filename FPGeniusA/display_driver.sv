`include "genius_config.svh"

// displays: HEX7-6 cronometro, HEX5-4 recorde, HEX3-2 j2, HEX1-0 j1
module display_driver (
	input  logic        rst_all, // 1 = jogo desligado, apaga tudo
	input  logic [3:0]  tm_tens, tm_units,
	input  logic [7:0]  record, // bcd {dezena, unidade}
	input  logic [7:0]  score2,
	input  logic [7:0]  score1,
	output logic [55:0] hex_flat // {HEX7, ..., HEX0}
);

	logic [3:0] digit [7:0];
	logic [7:0] blank;
	logic [6:0] seg   [7:0];

	assign digit[7] = tm_tens;        assign digit[6] = tm_units;
	assign digit[5] = record[7:4];    assign digit[4] = record[3:0];
	assign digit[3] = score2[7:4];    assign digit[2] = score2[3:0];
	assign digit[1] = score1[7:4];    assign digit[0] = score1[3:0];

	assign blank[7] = rst_all | (digit[7] == 4'd0);
	assign blank[6] = rst_all;
	assign blank[5] = rst_all | (digit[5] == 4'd0);
	assign blank[4] = rst_all;
	assign blank[3] = rst_all | (digit[3] == 4'd0);
	assign blank[2] = rst_all;
	assign blank[1] = rst_all | (digit[1] == 4'd0);
	assign blank[0] = rst_all;

	decoder7 d7 (.In(digit[7]), .blank(blank[7]), .Out(seg[7]));
	decoder7 d6 (.In(digit[6]), .blank(blank[6]), .Out(seg[6]));
	decoder7 d5 (.In(digit[5]), .blank(blank[5]), .Out(seg[5]));
	decoder7 d4 (.In(digit[4]), .blank(blank[4]), .Out(seg[4]));
	decoder7 d3 (.In(digit[3]), .blank(blank[3]), .Out(seg[3]));
	decoder7 d2 (.In(digit[2]), .blank(blank[2]), .Out(seg[2]));
	decoder7 d1 (.In(digit[1]), .blank(blank[1]), .Out(seg[1]));
	decoder7 d0 (.In(digit[0]), .blank(blank[0]), .Out(seg[0]));

	assign hex_flat = {seg[7], seg[6], seg[5], seg[4], seg[3], seg[2], seg[1], seg[0]};

endmodule
