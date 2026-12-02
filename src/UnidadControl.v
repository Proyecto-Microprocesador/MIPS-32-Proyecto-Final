`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////
// Unidad de Control (monociclo)
// Entrada: op = instruccion[31:26]
// Genera las senales de control de todo el datapath.
// Extiende las tablas de las diapositivas 19 y 24 con addi, andi, ori, slti,
// bne, bgtz y j. En las casillas "X" (no importa) se pone 0 para simplificar.
//
//   Senal      | Que hace
//   RegDst     | 1: registro destino = rd (tipo R)   0: = rt (tipo I)
//   ALUSrc     | 1: segundo operando de la ALU = inmediato   0: = DR2
//   MemtoReg   | 1: al registro se escribe el dato de memoria (lw)
//   RegWrite   | 1: escribe en el Banco de Registros
//   MemRead    | 1: lee Memoria de Datos      MemWrite | 1: escribe (sw)
//   Branch     | beq    BranchNE | bne    BranchGTZ | bgtz
//   Jump       | j
//   ZeroExt    | 1: el inmediato se extiende con CEROS (andi, ori); 0: con signo
//   ALUOp      | 3 bits para el ALU Control (ver docs/alu_control.md)
//
// Nota sobre nop: la palabra 0x00000000 se decodifica como tipo R y escribiria
// en $0, pero el Banco de Registros ignora las escrituras en $0. No hace falta
// logica extra.
//////////////////////////////////////////////////////////////////////////////
module UnidadControl(
	input      [5:0] op,
	output reg       RegDst,
	output reg       ALUSrc,
	output reg       MemtoReg,
	output reg       RegWrite,
	output reg       MemRead,
	output reg       MemWrite,
	output reg       Branch,
	output reg       BranchNE,
	output reg       BranchGTZ,
	output reg       Jump,
	output reg       ZeroExt,
	output reg [2:0] ALUOp
);

always @*
begin
	// valores por defecto: instruccion que no hace nada
	RegDst = 0; ALUSrc = 0; MemtoReg = 0; RegWrite = 0; MemRead = 0;
	MemWrite = 0; Branch = 0; BranchNE = 0; BranchGTZ = 0; Jump = 0; ZeroExt = 0;
	ALUOp = 3'b000;

	case (op)
		6'b000000: begin                    // tipo R (add, sub, and, or, nor, slt, nop)
			RegDst = 1; RegWrite = 1; ALUOp = 3'b010;
		end
		6'b100011: begin                    // lw
			ALUSrc = 1; MemtoReg = 1; RegWrite = 1; MemRead = 1; ALUOp = 3'b000;
		end
		6'b101011: begin                    // sw
			ALUSrc = 1; MemWrite = 1; ALUOp = 3'b000;
		end
		6'b001000: begin                    // addi
			ALUSrc = 1; RegWrite = 1; ALUOp = 3'b000;
		end
		6'b001100: begin                    // andi
			ALUSrc = 1; RegWrite = 1; ZeroExt = 1; ALUOp = 3'b011;
		end
		6'b001101: begin                    // ori
			ALUSrc = 1; RegWrite = 1; ZeroExt = 1; ALUOp = 3'b100;
		end
		6'b001010: begin                    // slti
			ALUSrc = 1; RegWrite = 1; ALUOp = 3'b101;
		end
		6'b000100: begin                    // beq
			Branch = 1; ALUOp = 3'b001;
		end
		6'b000101: begin                    // bne
			BranchNE = 1; ALUOp = 3'b001;
		end
		6'b000111: begin                    // bgtz
			BranchGTZ = 1; ALUOp = 3'b001;
		end
		6'b000010: begin                    // j
			Jump = 1;
		end
		default: ;                          // opcode desconocido: no hace nada
	endcase
end

endmodule
