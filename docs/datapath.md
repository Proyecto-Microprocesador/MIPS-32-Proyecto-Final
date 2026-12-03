# Conexiones de MIPS_Top (Sprint 5)

Sigue el datapath de la diapositiva 17. `I` = `Instruccion` (salida de la Memoria de Instrucciones).

| Bloque (instancia) | Entradas | Salidas |
|---|---|---|
| PC (`ProgramCounter`) | CLK, rst, PC_in | PC_out |
| MI (`MemoriaInstrucciones`) | PC_out | I |
| SumaPC (`Sumador`) | PC_out, 4 | PC_mas4 |
| UC (`UnidadControl`) | I[31:26] | RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, BranchNE, BranchGTZ, Jump, ZeroExt, ALUOp |
| Mux2 (RegDst, 5 bits) | I[20:16] (rt), I[15:11] (rd) | AW |
| BR (`BancoRegistros`) | I[25:21] (AR1), I[20:16] (AR2), AW, DW, RegWrite | DR1, DR2 |
| ExtSigno (`ExtensorSigno`) | I[15:0] | ImmSigno (32 bits) |
| ExtCero (`ExtensorCero`) | I[15:0] | ImmCero (32 bits) |
| MuxExt (`Mux2a1`, N=32) | ImmSigno, ImmCero, ZeroExt | Inmediato |
| Mux3 (ALUSrc) | DR2, Inmediato | ALU_B |
| ALUCtl (`ALUControl`) | ALUOp, I[5:0] | ALUctl |
| ALU (`MIPSALU`) | ALUctl, DR1, ALU_B | ALUOut, Zero |
| MD (`MemoriaDatos`) | ALUOut (dirección de byte, índice [9:2]), DR2 (dato), MemWrite, MemRead | DatoMemoria |
| Mux1 (MemtoReg) | ALUOut, DatoMemoria | DW |
| ShiftBranch (`ShiftLeft2`) | Inmediato | Offset_x4 |
| SumaBranch (`Sumador`) | PC_mas4, Offset_x4 | DirBranch |
| LogSalto (`LogicaSalto`) | Branch, BranchNE, BranchGTZ, Zero, ALUOut[31] | PCSrc |
| Mux4 (PCSrc) | PC_mas4, DirBranch | PC_branch |
| ShiftJump (`ShiftLeftJ`) | I[25:0] | Index_x4 (28 bits) |
| Mux5 (Jump) | PC_branch, {PC_mas4[31:28], Index_x4} | PC_in |

## Un ciclo de reloj
1. El PC entrega la dirección y la Memoria de Instrucciones devuelve la instrucción.
2. La Unidad de Control decodifica el opcode y el Banco de Registros lee rs y rt.
3. La ALU opera (ALU Control elige la operación) y, si hace falta, se accede a la Memoria de Datos.
4. En el flanco de subida se actualiza el PC y se escribe el resultado en el Banco de Registros o en la memoria.
