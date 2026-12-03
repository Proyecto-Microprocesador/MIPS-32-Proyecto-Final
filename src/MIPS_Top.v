`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////
// MIPS_Top - Microprocesador MIPS de 32 bits, monociclo
// Conecta todos los modulos segun el datapath de la diapositiva 17.
//
//  Busqueda : PC -> Memoria de Instrucciones ;  PC + 4
//  Decodif. : Unidad de Control (op), Banco de Registros (rs, rt)
//  Ejecucion: Extensores (signo y ceros), MuxExt (ZeroExt), Mux3 (ALUSrc), ALU Control + MIPSALU
//  Memoria  : Memoria de Datos (lw / sw)
//  Escritura: Mux1 (MemtoReg) -> Banco de Registros
//  Salto    : Shift Left 2 + Sumador (branch), Mux4 (PCSrc), Mux5 (Jump)
//
// Parametros: ROM_FILE = programa a ejecutar, RAM_FILE = datos iniciales
//////////////////////////////////////////////////////////////////////////////
module MIPS_Top #(
	parameter ROM_FILE = "instrucciones.txt",
	parameter RAM_FILE = "datos.txt",
	parameter REG_FILE = "registros.txt"
)(
	input CLK,
	input rst
);

// ---------------- cables ----------------
wire [31:0] PC_out, PC_in, PC_mas4;
wire [31:0] Instruccion;

// senales de control
wire        RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite;
wire        Branch, BranchNE, BranchGTZ, Jump, ZeroExt;
wire [2:0]  ALUOp;
wire [3:0]  ALUctl;

// banco de registros
wire [4:0]  AW;
wire [31:0] DR1, DR2, DW;

// ALU y memoria de datos
wire [31:0] ImmSigno, ImmCero, Inmediato, ALU_B, ALUOut, DatoMemoria;
wire        Zero;

// saltos
wire [31:0] Offset_x4, DirBranch, PC_branch;
wire [27:0] Index_x4;
wire [31:0] DirJump;
wire        PCSrc;

// ---------------- busqueda de instruccion ----------------
ProgramCounter PC (.CLK(CLK), .rst(rst), .PC_in(PC_in), .PC_out(PC_out));

MemoriaInstrucciones #(.FILE(ROM_FILE)) MI (.Dir(PC_out), .Instruccion(Instruccion));

Sumador SumaPC (.A(PC_out), .B(32'd4), .Suma(PC_mas4));

// ---------------- unidad de control ----------------
UnidadControl UC (
	.op(Instruccion[31:26]),
	.RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg), .RegWrite(RegWrite),
	.MemRead(MemRead), .MemWrite(MemWrite),
	.Branch(Branch), .BranchNE(BranchNE), .BranchGTZ(BranchGTZ), .Jump(Jump),
	.ZeroExt(ZeroExt), .ALUOp(ALUOp)
);

// ---------------- banco de registros ----------------
Mux2a1 #(.N(5)) Mux2 (.D0(Instruccion[20:16]), .D1(Instruccion[15:11]), .Sel(RegDst), .Y(AW));

BancoRegistros #(.FILE(REG_FILE)) BR (
	.CLK(CLK), .RegWrite(RegWrite),
	.AR1(Instruccion[25:21]), .AR2(Instruccion[20:16]), .AW(AW), .DW(DW),
	.DR1(DR1), .DR2(DR2)
);

// ---------------- ejecucion ----------------
ExtensorSigno ExtSigno (.in(Instruccion[15:0]), .out(ImmSigno));   // addi, slti, lw, sw, beq...
ExtensorCero  ExtCero  (.in(Instruccion[15:0]), .out(ImmCero));    // andi, ori
Mux2a1 #(.N(32)) MuxExt (.D0(ImmSigno), .D1(ImmCero), .Sel(ZeroExt), .Y(Inmediato));

Mux2a1 #(.N(32)) Mux3 (.D0(DR2), .D1(Inmediato), .Sel(ALUSrc), .Y(ALU_B));

ALUControl ALUCtl (.ALUOp(ALUOp), .funct(Instruccion[5:0]), .ALUctl(ALUctl));

MIPSALU ALU (.ALUctl(ALUctl), .A(DR1), .B(ALU_B), .ALUOut(ALUOut), .Zero(Zero));

// ---------------- memoria de datos y escritura de resultado ----------------
MemoriaDatos #(.FILE(RAM_FILE)) MD (
	.CLK(CLK), .MemWrite(MemWrite), .MemRead(MemRead),
	.Direccion(ALUOut), .DatoEscritura(DR2), .DatoLectura(DatoMemoria)
);

Mux2a1 #(.N(32)) Mux1 (.D0(ALUOut), .D1(DatoMemoria), .Sel(MemtoReg), .Y(DW));

// ---------------- saltos ----------------
ShiftLeft2 ShiftBranch (.in(Inmediato), .out(Offset_x4));

Sumador SumaBranch (.A(PC_mas4), .B(Offset_x4), .Suma(DirBranch));

LogicaSalto LogSalto (
	.Branch(Branch), .BranchNE(BranchNE), .BranchGTZ(BranchGTZ),
	.Zero(Zero), .Signo(ALUOut[31]), .PCSrc(PCSrc)
);

Mux2a1 #(.N(32)) Mux4 (.D0(PC_mas4), .D1(DirBranch), .Sel(PCSrc), .Y(PC_branch));

ShiftLeftJ ShiftJump (.in(Instruccion[25:0]), .out(Index_x4));

assign DirJump = {PC_mas4[31:28], Index_x4};

Mux2a1 #(.N(32)) Mux5 (.D0(PC_branch), .D1(DirJump), .Sel(Jump), .Y(PC_in));

endmodule
