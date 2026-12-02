`timescale 1ns/1ps
// Prueba del microprocesador completo con el programa 2 (programa2.txt)
//   bucle con bgtz, andi, ori, and, or, nor, slti (con negativo), bne, sw y j
module MIPS_Top_P2_tb;

reg CLK, rst;

MIPS_Top #(.ROM_FILE("programa2.txt"), .RAM_FILE("datos.txt")) uut(.CLK(CLK), .rst(rst));

integer errores = 0, total = 0;

initial CLK = 0;
always #5 CLK = ~CLK;

always @(negedge CLK)
	if (!rst)
		$display("   t=%0t | PC=%2d | Instruccion=0x%h", $time, uut.PC_out, uut.Instruccion);

task chequeaReg(input [4:0] r, input [31:0] esp, input [255:0] nombre);
	begin
		total = total + 1;
		if (uut.BR.banco[r] === esp)
			$display("PASS %0s | $%0d = %0d", nombre, r, $signed(uut.BR.banco[r]));
		else begin
			$display("FAIL %0s | $%0d = %0d (esp %0d)", nombre, r, $signed(uut.BR.banco[r]), $signed(esp));
			errores = errores + 1;
		end
	end
endtask

task chequeaMem(input [7:0] d, input [31:0] esp, input [255:0] nombre);
	begin
		total = total + 1;
		if (uut.MD.mem[d] === esp)
			$display("PASS %0s | mem[%0d] = %0d", nombre, d, uut.MD.mem[d]);
		else begin
			$display("FAIL %0s | mem[%0d] = %0d (esp %0d)", nombre, d, uut.MD.mem[d], esp);
			errores = errores + 1;
		end
	end
endtask

initial begin
	$dumpfile("MIPS_Top_P2_tb.vcd"); $dumpvars(0, MIPS_Top_P2_tb);

	rst = 1; @(posedge CLK); #1;
	rst = 0;

	// 28 instrucciones hasta llegar al "j" final; se dan 40 ciclos de margen
	repeat (40) @(posedge CLK);
	#1;

	$display("---- Revision de registros y memoria (programa 2) ----");
	chequeaReg(5'd8,  32'd0,          "bucle bgtz: contador = 0 ");
	chequeaReg(5'd9,  32'd15,         "bucle: suma 5+4+3+2+1    ");
	chequeaMem(8'd0,  32'd15,         "sw   mem[0] = 15         ");
	chequeaReg(5'd10, 32'd12,         "andi 15 & 12             ");
	chequeaReg(5'd11, 32'd31,         "ori  15 | 16             ");
	chequeaReg(5'd12, 32'd12,         "and  15 & 12             ");
	chequeaReg(5'd13, 32'd31,         "or   12 | 31             ");
	chequeaReg(5'd14, 32'hFFFFFFF3,   "nor  ~(12 | 0)           ");
	chequeaReg(5'd15, 32'd1,          "slti 0 < 1               ");
	chequeaReg(5'd16, -32'sd4,        "addi negativo -4         ");
	chequeaReg(5'd17, 32'd1,          "slti -4 < 1 (con signo)  ");
	chequeaReg(5'd18, 32'd0,          "bne  salta, $s2 sigue 0  ");
	chequeaReg(5'd19, 32'd7,          "addi despues del bne     ");
	total = total + 1;
	if (uut.PC_out === 32'd68)
		$display("PASS j    el PC se queda en 68 (fin)");
	else begin
		$display("FAIL j    PC=%0d (esp 68)", uut.PC_out);
		errores = errores + 1;
	end

	$display("---- MIPS_Top_P2_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
