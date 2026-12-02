`timescale 1ns/1ps
// Mini integracion del Sprint 4: Memoria de Instrucciones --> Unidad de Control
// --> ALU Control. Lee el programa de prueba y revisa las senales de cada instruccion.
module Control_ALUControl_tb;

reg  [31:0] Dir;
wire [31:0] Instruccion;
wire RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, BranchNE, BranchGTZ, Jump, ZeroExt;
wire [2:0] ALUOp;
wire [3:0] ALUctl;

MemoriaInstrucciones #(.FILE("instrucciones.txt")) mi(.Dir(Dir), .Instruccion(Instruccion));

UnidadControl uc(.op(Instruccion[31:26]), .RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg),
                 .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite), .Branch(Branch),
                 .BranchNE(BranchNE), .BranchGTZ(BranchGTZ), .Jump(Jump), .ZeroExt(ZeroExt), .ALUOp(ALUOp));

ALUControl ac(.ALUOp(ALUOp), .funct(Instruccion[5:0]), .ALUctl(ALUctl));

integer errores = 0, total = 0;

task chequea(input [31:0] d, input [3:0] esp_ctl, input esp_rw, input esp_mw,
             input esp_br, input esp_j, input [255:0] nombre);
	begin
		Dir = d; #10;
		total = total + 1;
		if (ALUctl === esp_ctl && RegWrite === esp_rw && MemWrite === esp_mw &&
		    Branch === esp_br && Jump === esp_j)
			$display("PASS %0s | PC=%2d | ALUctl=%b RegWrite=%b MemWrite=%b Branch=%b Jump=%b",
			         nombre, Dir, ALUctl, RegWrite, MemWrite, Branch, Jump);
		else begin
			$display("FAIL %0s | PC=%2d | ALUctl=%b RegWrite=%b MemWrite=%b Branch=%b Jump=%b",
			         nombre, Dir, ALUctl, RegWrite, MemWrite, Branch, Jump);
			errores = errores + 1;
		end
	end
endtask

initial begin
	$dumpfile("Control_ALUControl_tb.vcd"); $dumpvars(0, Control_ALUControl_tb);

	//         PC   ALUctl RegW MemW Br  J
	chequea(32'd0,  4'b0010, 1, 0, 0, 0, "addi $t0,$zero,5   ");
	chequea(32'd4,  4'b0010, 1, 0, 0, 0, "addi $t1,$zero,3   ");
	chequea(32'd8,  4'b0010, 1, 0, 0, 0, "add  $t2,$t0,$t1   ");
	chequea(32'd12, 4'b0110, 1, 0, 0, 0, "sub  $t3,$t0,$t1   ");
	chequea(32'd16, 4'b0010, 0, 1, 0, 0, "sw   $t2,20($zero) ");
	chequea(32'd20, 4'b0010, 1, 0, 0, 0, "lw   $t4,20($zero) ");
	chequea(32'd24, 4'b0111, 1, 0, 0, 0, "slt  $t5,$t1,$t0   ");
	chequea(32'd28, 4'b0110, 0, 0, 1, 0, "beq  $t2,$t4,1     ");
	chequea(32'd32, 4'b0010, 1, 0, 0, 0, "addi $t6,$zero,99  ");
	chequea(32'd36, 4'b0000, 1, 0, 0, 0, "nop (escribe en $0)");
	chequea(32'd40, 4'b0010, 0, 0, 0, 1, "j    0             ");

	$display("---- Control_ALUControl_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
