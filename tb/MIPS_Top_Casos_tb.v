`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////
// Testbench por casos: ejecuta UNA instruccion a la vez desde el estado inicial
// documentado (registros.txt + datos.txt + los valores indicados en cada caso).
// Para cada caso: instruccion en ensamblador y codigo maquina, PC inicial,
// controles esperados vs observados, resultado esperado vs observado, siguiente
// PC y verificacion de que ningun otro registro cambio.
// Escribe validacion_resultados.csv (separador ;) con una fila por caso.
//////////////////////////////////////////////////////////////////////////////
module MIPS_Top_Casos_tb;

reg CLK, rst;
MIPS_Top #(.ROM_FILE("instrucciones.txt"), .RAM_FILE("datos.txt"), .REG_FILE("registros.txt")) uut(.CLK(CLK), .rst(rst));

integer errores = 0, total = 0, fd, otros;
reg [31:0] pre [0:31];

// controles observados: RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch BranchNE BranchGTZ Jump ZeroExt ALUOp(3) ALUctl(4)
wire [17:0] ctl_obs = {uut.RegDst, uut.ALUSrc, uut.MemtoReg, uut.RegWrite, uut.MemRead, uut.MemWrite,
                       uut.Branch, uut.BranchNE, uut.BranchGTZ, uut.Jump, uut.ZeroExt, uut.ALUOp, uut.ALUctl};

initial CLK = 0;
always #5 CLK = ~CLK;

// kind: 0 = registro destino (dest), 1 = palabra de memoria en la direccion de byte dest, 2 = solo el PC
task caso(input integer n, input [8*24-1:0] asm, input [31:0] code, input [31:0] pc_ini, input [8*40-1:0] ini,
          input [4:0] ra, input [31:0] va, input [4:0] rb, input [31:0] vb,
          input [17:0] ctl_esp, input [1:0] kind, input [31:0] dest, input [31:0] esp, input [31:0] pc_esp);
	reg [17:0] c; reg [31:0] obs, alu, pc_obs; reg ok; integer k;
	begin
		@(negedge CLK);
		// ---- estado inicial documentado
		for (k = 0; k < 256; k = k + 1) begin uut.MI.mem[k] = 32'd0; uut.MD.mem[k] = 32'd0; end
		$readmemb("registros.txt", uut.BR.banco);
		$readmemb("datos.txt", uut.MD.mem);
		uut.BR.banco[0] = 32'd0;
		if (ra != 0) uut.BR.banco[ra] = va;
		if (rb != 0) uut.BR.banco[rb] = vb;
		uut.PC.PC_out = pc_ini;
		uut.MI.mem[pc_ini[9:2]] = code;
		for (k = 0; k < 32; k = k + 1) pre[k] = uut.BR.banco[k];
		#2;
		c = ctl_obs; alu = uut.ALUOut;
		// ---- un ciclo de reloj
		@(posedge CLK); #1;
		pc_obs = uut.PC_out;
		otros = 0;
		for (k = 0; k < 32; k = k + 1) if (!(kind == 0 && k == dest) && uut.BR.banco[k] !== pre[k]) otros = otros + 1;
		if (kind == 0) obs = uut.BR.banco[dest]; else if (kind == 1) obs = uut.MD.mem[dest[9:2]]; else obs = pc_obs;
		ok = (c === ctl_esp) && (obs === esp) && (pc_obs === pc_esp) && (otros == 0);
		total = total + 1; if (!ok) errores = errores + 1;
		$display("%0s CASO %2d | %0s | cod=0x%h | PC=%0d | ctl %b %s | res esp=%0d obs=%0d | PCsig esp=%0d obs=%0d | otros cambios=%0d",
			ok ? "PASS" : "FAIL", n, asm, code, pc_ini, c, (c === ctl_esp) ? "ok" : "DIFIERE", $signed(esp), $signed(obs), pc_esp, pc_obs, otros);
		$display("ROW|%0d|%0s|%h|%0d|%0s|%b|%b|%0d|%0d|%0d|%0d|%0d|%0d|%0s", n, asm, code, pc_ini, ini, ctl_esp, c, kind, dest, $signed(esp), $signed(obs), alu, pc_esp, ok ? "PASS" : "FAIL");
		$fdisplay(fd, "%0d;%0s;%h;%0d;%0s;%b;%b;%0d;%0d;%0d;%0d;%0d;%0d;%0s", n, asm, code, pc_ini, ini, ctl_esp, c, kind, dest, $signed(esp), $signed(obs), alu, pc_obs, ok ? "PASS" : "FAIL");
	end
endtask

initial begin
	$dumpfile("MIPS_Top_Casos_tb.vcd"); $dumpvars(0, MIPS_Top_Casos_tb);
	fd = $fopen("validacion_resultados.csv", "w");
	$fdisplay(fd, "caso;instruccion;codigo_hex;pc_inicial;estado_inicial;controles_esperados;controles_observados;tipo_resultado;destino;esperado;observado;aluout;pc_siguiente;resultado");
	rst = 0;
	caso(1, "add $t2, $t0, $t1", 32'h01095020, 0, "$t0=5 $t1=3", 8, 32'h00000005, 9, 32'h00000003, 18'b100100000000100010, 0, 32'h0000000A, 32'h00000008, 32'h00000004);
	caso(2, "sub $t2, $t0, $t1", 32'h01095022, 0, "$t0=5 $t1=3", 8, 32'h00000005, 9, 32'h00000003, 18'b100100000000100110, 0, 32'h0000000A, 32'h00000002, 32'h00000004);
	caso(3, "sub $t2, $t0, $t1", 32'h01095022, 0, "$t0=3 $t1=5 (resultado negativo)", 8, 32'h00000003, 9, 32'h00000005, 18'b100100000000100110, 0, 32'h0000000A, 32'hFFFFFFFE, 32'h00000004);
	caso(4, "slt $t2, $t0, $t1", 32'h0109502A, 0, "$t0=3 $t1=5 (verdadera)", 8, 32'h00000003, 9, 32'h00000005, 18'b100100000000100111, 0, 32'h0000000A, 32'h00000001, 32'h00000004);
	caso(5, "slt $t2, $t0, $t1", 32'h0109502A, 0, "$t0=5 $t1=3 (falsa)", 8, 32'h00000005, 9, 32'h00000003, 18'b100100000000100111, 0, 32'h0000000A, 32'h00000000, 32'h00000004);
	caso(6, "slt $t2, $t0, $t1", 32'h0109502A, 0, "$t0=-1 $t1=1 (con signo)", 8, 32'hFFFFFFFF, 9, 32'h00000001, 18'b100100000000100111, 0, 32'h0000000A, 32'h00000001, 32'h00000004);
	caso(7, "or $t2, $t0, $t1", 32'h01095025, 0, "$t0=0x0F0F $t1=0x00FF", 8, 32'h00000F0F, 9, 32'h000000FF, 18'b100100000000100001, 0, 32'h0000000A, 32'h00000FFF, 32'h00000004);
	caso(8, "and $t2, $t0, $t1", 32'h01095024, 0, "$t0=0x0F0F $t1=0x00FF", 8, 32'h00000F0F, 9, 32'h000000FF, 18'b100100000000100000, 0, 32'h0000000A, 32'h0000000F, 32'h00000004);
	caso(9, "nor $t2, $t0, $t1", 32'h01095027, 0, "$t0=0x0F0F $t1=0x00FF (extra)", 8, 32'h00000F0F, 9, 32'h000000FF, 18'b100100000000101100, 0, 32'h0000000A, 32'hFFFFF000, 32'h00000004);
	caso(10, "addi $t1, $t0, 7", 32'h21090007, 0, "$t0=5", 8, 32'h00000005, 0, 32'h00000000, 18'b010100000000000010, 0, 32'h00000009, 32'h0000000C, 32'h00000004);
	caso(11, "addi $t1, $t0, -8", 32'h2109FFF8, 0, "$t0=5 (inmediato negativo)", 8, 32'h00000005, 0, 32'h00000000, 18'b010100000000000010, 0, 32'h00000009, 32'hFFFFFFFD, 32'h00000004);
	caso(12, "slti $t1, $t0, 10", 32'h2909000A, 0, "$t0=4 (verdadera)", 8, 32'h00000004, 0, 32'h00000000, 18'b010100000001010111, 0, 32'h00000009, 32'h00000001, 32'h00000004);
	caso(13, "slti $t1, $t0, 10", 32'h2909000A, 0, "$t0=20 (falsa)", 8, 32'h00000014, 0, 32'h00000000, 18'b010100000001010111, 0, 32'h00000009, 32'h00000000, 32'h00000004);
	caso(14, "slti $t1, $t0, -1", 32'h2909FFFF, 0, "$t0=-5 (inmediato negativo)", 8, 32'hFFFFFFFB, 0, 32'h00000000, 18'b010100000001010111, 0, 32'h00000009, 32'h00000001, 32'h00000004);
	caso(15, "andi $t1, $t0, 0x00FF", 32'h310900FF, 0, "$t0=0x00001234", 8, 32'h00001234, 0, 32'h00000000, 18'b010100000010110000, 0, 32'h00000009, 32'h00000034, 32'h00000004);
	caso(16, "andi $t1, $t0, 0x8001", 32'h31098001, 0, "$t0=0xFFFFFFFF (bit 15 = 1)", 8, 32'hFFFFFFFF, 0, 32'h00000000, 18'b010100000010110000, 0, 32'h00000009, 32'h00008001, 32'h00000004);
	caso(17, "ori $t1, $t0, 0x00F0", 32'h350900F0, 0, "$t0=0x00000F00", 8, 32'h00000F00, 0, 32'h00000000, 18'b010100000011000001, 0, 32'h00000009, 32'h00000FF0, 32'h00000004);
	caso(18, "ori $t1, $t0, 0x8000", 32'h35098000, 0, "$t0=0x00000001 (bit 15 = 1)", 8, 32'h00000001, 0, 32'h00000000, 18'b010100000011000001, 0, 32'h00000009, 32'h00008001, 32'h00000004);
	caso(19, "lw $t1, 8($t0)", 32'h8D090008, 0, "$t0=20; mem[28]=609", 8, 32'h00000014, 0, 32'h00000000, 18'b011110000000000010, 0, 32'h00000009, 32'h00000261, 32'h00000004);
	caso(20, "lw $t1, -4($t0)", 32'h8D09FFFC, 0, "$t0=24; mem[20]=500 (offset negativo)", 8, 32'h00000018, 0, 32'h00000000, 18'b011110000000000010, 0, 32'h00000009, 32'h000001F4, 32'h00000004);
	caso(21, "sw $t1, 12($t0)", 32'hAD09000C, 0, "$t0=40 $t1=777", 8, 32'h00000028, 9, 32'h00000309, 18'b010001000000000010, 1, 32'h00000034, 32'h00000309, 32'h00000004);
	caso(22, "sw $t1, 0($t0)", 32'hAD090000, 0, "$t0=20 $t1=1234; mem[20]=500", 8, 32'h00000014, 9, 32'h000004D2, 18'b010001000000000010, 1, 32'h00000014, 32'h000004D2, 32'h00000004);
	caso(23, "beq $t0, $t1, 3", 32'h11090003, 16, "$t0=7 $t1=7; PC=16 (tomado)", 8, 32'h00000007, 9, 32'h00000007, 18'b000000100000010110, 2, 32'h00000000, 32'h00000020, 32'h00000020);
	caso(24, "beq $t0, $t1, 3", 32'h11090003, 16, "$t0=7 $t1=8; PC=16 (no tomado)", 8, 32'h00000007, 9, 32'h00000008, 18'b000000100000010110, 2, 32'h00000000, 32'h00000014, 32'h00000014);
	caso(25, "beq $t0, $t1, -3", 32'h1109FFFD, 40, "$t0=7 $t1=7; PC=40 (offset negativo)", 8, 32'h00000007, 9, 32'h00000007, 18'b000000100000010110, 2, 32'h00000000, 32'h00000020, 32'h00000020);
	caso(26, "j 25", 32'h08000019, 16, "PC=16", 0, 32'h00000000, 0, 32'h00000000, 18'b000000000100000010, 2, 32'h00000000, 32'h00000064, 32'h00000064);
	caso(27, "j 25", 32'h08000019, 268435472, "PC=0x10000010 (4 bits altos = 1)", 0, 32'h00000000, 0, 32'h00000000, 18'b000000000100000010, 2, 32'h00000000, 32'h10000064, 32'h10000064);
	caso(28, "add $zero, $t0, $t1", 32'h01090020, 0, "$t0=5 $t1=3 (escribe en $0)", 8, 32'h00000005, 9, 32'h00000003, 18'b100100000000100010, 0, 32'h00000000, 32'h00000000, 32'h00000004);
	caso(29, "bne $t0, $t1, 2", 32'h15090002, 8, "$t0=1 $t1=2; PC=8 (tomado, extra)", 8, 32'h00000001, 9, 32'h00000002, 18'b000000010000010110, 2, 32'h00000000, 32'h00000014, 32'h00000014);
	caso(30, "bne $t0, $t1, 2", 32'h15090002, 8, "$t0=2 $t1=2; PC=8 (no tomado, extra)", 8, 32'h00000002, 9, 32'h00000002, 18'b000000010000010110, 2, 32'h00000000, 32'h0000000C, 32'h0000000C);
	caso(31, "bgtz $t0, 2", 32'h1D000002, 8, "$t0=5; PC=8 (tomado, extra)", 8, 32'h00000005, 0, 32'h00000000, 18'b000000001000010110, 2, 32'h00000000, 32'h00000014, 32'h00000014);
	caso(32, "bgtz $t0, 2", 32'h1D000002, 8, "$t0=0; PC=8 (no tomado, extra)", 8, 32'h00000000, 0, 32'h00000000, 18'b000000001000010110, 2, 32'h00000000, 32'h0000000C, 32'h0000000C);
	caso(33, "bgtz $t0, 2", 32'h1D000002, 8, "$t0=-5; PC=8 (no tomado, extra)", 8, 32'hFFFFFFFB, 0, 32'h00000000, 18'b000000001000010110, 2, 32'h00000000, 32'h0000000C, 32'h0000000C);
	caso(34, "nop", 32'h00000000, 12, "PC=12 (extra)", 8, 32'h00000005, 0, 32'h00000000, 18'b100100000000100000, 2, 32'h00000000, 32'h00000010, 32'h00000010);

	$fclose(fd);
	$display("---- MIPS_Top_Casos_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
