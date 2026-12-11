`include "genius_config.svh"

// cronometro regressivo bcd de 60 ate 00, conta com o tick_1hz como enable
module timer60 (
	input  logic       clk, rst,
	input  logic       load,            // := 60
	input  logic       en, tick_1hz,
	output logic [3:0] tens, units,
	output logic       zero
);

	localparam logic [3:0] TENS_START  = 4'd6;
	localparam logic [3:0] UNITS_START = 4'd0;
	localparam logic [3:0] BCD_MAX     = 4'd9;

	// nasce em 60 sem precisar de reset
	initial begin
		tens  = TENS_START;
		units = UNITS_START;
	end

	assign zero = (tens == 4'd0) && (units == 4'd0);

	always_ff @(posedge clk or posedge rst)
		if (rst) begin
			tens  <= TENS_START;
			units <= UNITS_START;
		end
		else if (load) begin
			tens  <= TENS_START;
			units <= UNITS_START;
		end
		else if (tick_1hz && en && !zero) begin
			if (units == 4'd0) begin // x0 vira (x-1)9
				units <= BCD_MAX;
				tens  <= tens - 1'b1;
			end
			else
				units <= units - 1'b1;
		end

endmodule
