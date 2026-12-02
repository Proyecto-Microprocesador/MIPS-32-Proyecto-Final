`timescale 1ns/1ps
// Prueba del microprocesador completo con el programa 1 (instrucciones.txt)
//   addi, add, sub, sw, lw, slt, beq (salta una instruccion), nop, j
module MIPS_Top_tb;

reg CLK, rst;

MIPS_Top #(.ROM_FILE("instrucciones.txt"), .RAM_FILE("datos.txt")) uut(.CLK(CLK), .rst(rst));

integer errores = 0, total = 0;

initial CLK = 0;
always #5 CLK = ~CLK;

// muestra el PC y la instruccion de cada ciclo (en el flanco de bajada)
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
	$dumpfile("MIPS_Top_tb.vcd"); $dumpvars(0, MIPS_Top_tb);

	rst = 1; @(posedge CLK); #1;
	rst = 0;

	// el programa ejecuta 10 instrucciones antes de quedarse en el ciclo j 0
	repeat (10) @(posedge CLK);
	#1;

	$display("---- Revision de registros y memoria (programa 1) ----");
	chequeaReg(5'd8,  32'd5,  "addi $t0 = 5            ");
	chequeaReg(5'd9,  32'd3,  "addi $t1 = 3            ");
	chequeaReg(5'd10, 32'd8,  "add  $t2 = 5 + 3        ");
	chequeaReg(5'd11, 32'd2,  "sub  $t3 = 5 - 3        ");
	chequeaMem(8'd20, 32'd8,  "sw   guardo $t2 en 20   ");
	chequeaReg(5'd12, 32'd8,  "lw   $t4 = mem[20]      ");
	chequeaReg(5'd13, 32'd1,  "slt  $t5 = (3 < 5)      ");
	chequeaReg(5'd14, 32'd0,  "beq  salto, $t6 sigue 0 ");
	chequeaReg(5'd0,  32'd0,  "nop  $0 sigue en 0      ");
	chequeaMem(8'd24, 32'd780,"dato inicial intacto    ");

	$display("---- MIPS_Top_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
