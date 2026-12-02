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
	`timescale 1ns/1ps
// Usa datos.txt: direccion de BYTE 20 = 500, 24 = 780, 28 = 609 (diapositiva 26)
module MemoriaDatos_tb;

reg         CLK, MemWrite, MemRead;
reg  [31:0] Direccion, DatoEscritura;
wire [31:0] DatoLectura;

MemoriaDatos #(.FILE("datos.txt")) uut(.CLK(CLK), .MemWrite(MemWrite), .MemRead(MemRead),
                  .Direccion(Direccion), .DatoEscritura(DatoEscritura), .DatoLectura(DatoLectura));

integer errores = 0, total = 0;

initial CLK = 0;
always #5 CLK = ~CLK;

task lee(input [31:0] dir, input [31:0] esp, input [255:0] nombre);
	begin
		MemRead = 1; MemWrite = 0; Direccion = dir; #2;
		total = total + 1;
		if (DatoLectura === esp)
			$display("PASS %0s | Dir=%0d | Dato=%0d", nombre, Direccion, DatoLectura);
		else begin
			$display("FAIL %0s | Dir=%0d | Dato=%0d (esp %0d)", nombre, Direccion, DatoLectura, esp);
			errores = errores + 1;
		end
	end
endtask

task escribe(input hab, input [31:0] dir, input [31:0] dato);
	begin
		MemWrite = hab; MemRead = 0; Direccion = dir; DatoEscritura = dato;
		@(posedge CLK); #1;
		MemWrite = 0;
	end
endtask

initial begin
	$dumpfile("MemoriaDatos_tb.vcd"); $dumpvars(0, MemoriaDatos_tb);
	MemWrite = 0; MemRead = 0; Direccion = 0; DatoEscritura = 0;
	#10;

	// lw de los datos iniciales (direcciones de byte alineadas a 4)
	lee(32'd20, 32'd500, "lw dir 20 (inicial)  ");
	lee(32'd24, 32'd780, "lw dir 24 (inicial)  ");
	lee(32'd28, 32'd609, "lw dir 28 (inicial)  ");
	lee(32'd32, 32'd0,   "lw dir 32 (vacia)    ");
	lee(32'd0,  32'd0,   "lw dir 0 (vacia)     ");

	// sw y lw del mismo dato
	escribe(1, 32'd40, 32'd1234);
	lee(32'd40, 32'd1234, "sw dir 40 y lw       ");

	// una palabra ocupa 4 bytes: la dir 44 es otra palabra
	lee(32'd44, 32'd0,   "dir 44 no cambio     ");

	// sobrescribir un dato inicial
	escribe(1, 32'd20, 32'd99);
	lee(32'd20, 32'd99,  "sw sobre dir 20      ");

	// MemWrite = 0 no debe escribir
	escribe(0, 32'd48, 32'd555);
	lee(32'd48, 32'd0,   "MemWrite=0 no escribe");

	// MemRead = 0 -> la salida es 0
	MemRead = 0; Direccion = 32'd24; #2;
	total = total + 1;
	if (DatoLectura === 32'd0)
		$display("PASS MemRead=0 salida 0     | Dir=%0d | Dato=%0d", Direccion, DatoLectura);
	else begin
		$display("FAIL MemRead=0 salida 0     | Dato=%0d (esp 0)", DatoLectura);
		errores = errores + 1;
	end

	$display("---- MemoriaDatos_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule

	$finish;
end

endmodule
