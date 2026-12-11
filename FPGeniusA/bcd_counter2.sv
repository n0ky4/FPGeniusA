// contador bcd de 2 digitos (0 a 99) pra pontuacao
module bcd_counter2 (
	input  logic clk,
	input  logic rst,
	input  logic inc,
	output logic [7:0] score
);

	logic [3:0] dezena;
	logic [3:0] unidade;

	always_ff @(posedge clk or posedge rst) begin
		if (rst) begin
			dezena  <= 4'd0;
			unidade <= 4'd0;
		end
		else if (inc) begin
			if (dezena == 4'd9 && unidade == 4'd9) begin
				dezena  <= dezena;
				unidade <= unidade;
			end
			else if (unidade == 4'd9) begin
				unidade <= 4'd0;
				dezena  <= dezena + 4'd1;
			end
			else begin
				unidade <= unidade + 4'd1;
			end
		end
	end

	assign score = {dezena, unidade};

endmodule
