`timescale 1ns/1ps

module MIPSALU_tb;

reg  [3:0]  ALUctl;
reg  [31:0] A, B;
wire [31:0] ALUOut;
wire        Zero;

MIPSALU uut(.ALUctl(ALUctl), .A(A), .B(B), .ALUOut(ALUOut), .Zero(Zero));

integer errores = 0, total = 0;

task chequea(input [3:0] ctl, input [31:0] x, input [31:0] y,
             input [31:0] esp, input espZero, input [255:0] nombre);
	begin
		ALUctl = ctl; A = x; B = y; #10;
		total = total + 1;
		if (ALUOut === esp && Zero === espZero)
			$display("PASS %0s | A=%0d B=%0d | Out=%0d Zero=%b", nombre, $signed(A), $signed(B), $signed(ALUOut), Zero);
		else begin
			$display("FAIL %0s | A=%0d B=%0d | Out=%0d Zero=%b (esp %0d, %b)", nombre, $signed(A), $signed(B), $signed(ALUOut), Zero, $signed(esp), espZero);
			errores = errores + 1;
		end
	end
endtask

initial begin
	$dumpfile("MIPSALU_tb.vcd"); $dumpvars(0, MIPSALU_tb);

	// AND (0000)
	chequea(4'd0, 32'd12, 32'd10, 32'd8, 0,                   "AND  12 & 10         ");
	chequea(4'd0, 32'hFFFF0000, 32'h00FFFF00, 32'h00FF0000, 0,"AND  patron          ");
	chequea(4'd0, 32'd5, 32'd0, 32'd0, 1,                     "AND  con 0 (Zero=1)  ");
	// OR (0001)
	chequea(4'd1, 32'd12, 32'd10, 32'd14, 0,                  "OR   12 | 10         ");
	chequea(4'd1, 32'h0000FFFF, 32'hFFFF0000, 32'hFFFFFFFF, 0,"OR   patron          ");
	// SUMA (0010)
	chequea(4'd2, 32'd10, 32'd20, 32'd30, 0,                  "SUMA 10 + 20         ");
	chequea(4'd2, -32'sd5, 32'd12, 32'd7, 0,                  "SUMA -5 + 12         ");
	chequea(4'd2, 32'd5, -32'sd5, 32'd0, 1,                   "SUMA 5 + (-5) Zero=1 ");
	// RESTA (0110)
	chequea(4'd6, 32'd50, 32'd20, 32'd30, 0,                  "REST 50 - 20         ");
	chequea(4'd6, 32'd7,  32'd10, -32'sd3, 0,                 "REST 7 - 10          ");
	chequea(4'd6, 32'd100, 32'd100, 32'd0, 1,                 "REST iguales (beq)   ");
	// SLT (0111)
	chequea(4'd7, 32'd5,  32'd10, 32'd1, 0,                   "SLT  5 < 10          ");
	chequea(4'd7, 32'd10, 32'd5,  32'd0, 1,                   "SLT  10 < 5          ");
	chequea(4'd7, 32'd5,  32'd5,  32'd0, 1,                   "SLT  5 < 5           ");
	chequea(4'd7, -32'sd3, 32'd2, 32'd1, 0,                   "SLT  -3 < 2 (signo)  ");
	chequea(4'd7, 32'd2, -32'sd3, 32'd0, 1,                   "SLT  2 < -3 (signo)  ");
	// NOR (1100)
	chequea(4'd12, 32'd0, 32'd0, 32'hFFFFFFFF, 0,             "NOR  0 nor 0         ");
	chequea(4'd12, 32'd12, 32'd10, 32'hFFFFFFF1, 0,           "NOR  12 nor 10       ");
	chequea(4'd12, 32'hFFFFFFFF, 32'd0, 32'd0, 1,             "NOR  todo unos       ");
	// codigo no usado
	chequea(4'd15, 32'd99, 32'd1, 32'd0, 1,                   "codigo invalido -> 0 ");

	$display("---- MIPSALU_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
