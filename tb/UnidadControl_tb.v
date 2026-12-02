`timescale 1ns/1ps

module UnidadControl_tb;

reg  [5:0] op;
wire RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
wire Branch, BranchNE, BranchGTZ, Jump, ZeroExt;
wire [2:0] ALUOp;

UnidadControl uut(.op(op), .RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg),
                  .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
                  .Branch(Branch), .BranchNE(BranchNE), .BranchGTZ(BranchGTZ),
                  .Jump(Jump), .ZeroExt(ZeroExt), .ALUOp(ALUOp));

integer errores = 0, total = 0;

// orden del vector: RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch BranchNE BranchGTZ Jump ZeroExt ALUOp(3)
wire [13:0] salidas = {RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
                       Branch, BranchNE, BranchGTZ, Jump, ZeroExt, ALUOp};

task chequea(input [5:0] codigo, input [13:0] esp, input [255:0] nombre);
	begin
		op = codigo; #10;
		total = total + 1;
		if (salidas === esp)
			$display("PASS %0s | op=%b | %b", nombre, op, salidas);
		else begin
			$display("FAIL %0s | op=%b | obtenido %b esperado %b", nombre, op, salidas, esp);
			errores = errores + 1;
		end
	end
endtask

initial begin
	$dumpfile("UnidadControl_tb.vcd"); $dumpvars(0, UnidadControl_tb);

	// orden: RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch BranchNE BranchGTZ Jump ZeroExt ALUOp
	chequea(6'b000000, 14'b1_0_0_1_0_0_0_0_0_0_0_010, "R (add/sub/and/or/..)");
	chequea(6'b100011, 14'b0_1_1_1_1_0_0_0_0_0_0_000, "lw                  ");
	chequea(6'b101011, 14'b0_1_0_0_0_1_0_0_0_0_0_000, "sw                  ");
	chequea(6'b001000, 14'b0_1_0_1_0_0_0_0_0_0_0_000, "addi                ");
	chequea(6'b001100, 14'b0_1_0_1_0_0_0_0_0_0_1_011, "andi                ");
	chequea(6'b001101, 14'b0_1_0_1_0_0_0_0_0_0_1_100, "ori                 ");
	chequea(6'b001010, 14'b0_1_0_1_0_0_0_0_0_0_0_101, "slti                ");
	chequea(6'b000100, 14'b0_0_0_0_0_0_1_0_0_0_0_001, "beq                 ");
	chequea(6'b000101, 14'b0_0_0_0_0_0_0_1_0_0_0_001, "bne                 ");
	chequea(6'b000111, 14'b0_0_0_0_0_0_0_0_1_0_0_001, "bgtz                ");
	chequea(6'b000010, 14'b0_0_0_0_0_0_0_0_0_1_0_000, "j                   ");
	chequea(6'b111111, 14'b0_0_0_0_0_0_0_0_0_0_0_000, "opcode desconocido  ");

	$display("---- UnidadControl_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
