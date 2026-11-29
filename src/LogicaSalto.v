`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////
// Logica de salto condicional
// Reemplaza la compuerta AND (Branch & Zero) del datapath por una version que
// tambien soporta bne y bgtz. Su salida PCSrc es el selector del Mux4.
//
//   beq  : salta si Zero = 1                (rs - rt = 0)
//   bne  : salta si Zero = 0                (rs - rt != 0)
//   bgtz : salta si rs > 0. Como rt = 0, la ALU calcula rs - 0 = rs, asi que
//          salta si Zero = 0 (rs != 0) y Signo = 0 (ALUOut[31], no es negativo)
//////////////////////////////////////////////////////////////////////////////
module LogicaSalto(
	input  Branch,
	input  BranchNE,
	input  BranchGTZ,
	input  Zero,
	input  Signo,       // ALUOut[31]
	output PCSrc
);

assign PCSrc = (Branch    &  Zero)
             | (BranchNE  & ~Zero)
             | (BranchGTZ & ~Zero & ~Signo);

endmodule
