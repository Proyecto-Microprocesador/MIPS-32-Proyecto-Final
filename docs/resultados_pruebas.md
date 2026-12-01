# Resultados de las pruebas

Todos los testbenches se simularon al terminar el proyecto.

| Sprint | Testbench | Casos | Errores |
|---|---|---|---|
| 1 | `ExtensorSigno_tb.v` | 6 | 0 |
| 1 | `Mux2a1_tb.v` | 6 | 0 |
| 1 | `PC_Sumador_tb.v` | 8 | 0 |
| 1 | `ProgramCounter_tb.v` | 6 | 0 |
| 1 | `ShiftLeft2_tb.v` | 7 | 0 |
| 1 | `Sumador_tb.v` | 5 | 0 |
| 2 | `BancoRegistros_tb.v` | 8 | 0 |
| 2 | `Fetch_tb.v` | 11 | 0 |
| 2 | `MemoriaDatos_tb.v` | 9 | 0 |
| 2 | `MemoriaInstrucciones_tb.v` | 13 | 0 |
| 3 | `ALUControl_tb.v` | 13 | 0 |
| 3 | `ALU_ALUControl_tb.v` | 15 | 0 |
| 3 | `MIPSALU_tb.v` | 20 | 0 |
| 4 | `Control_ALUControl_tb.v` | 11 | 0 |
| 4 | `LogicaSalto_tb.v` | 9 | 0 |
| 4 | `UnidadControl_tb.v` | 12 | 0 |
| 5 | `MIPS_Top_P2_tb.v` | 14 | 0 |
| 5 | `MIPS_Top_tb.v` | 10 | 0 |
| | **Total** | **183** | **0** |

## Pruebas del procesador completo

- `MIPS_Top_tb` ejecuta el **programa 1** (`instrucciones.txt`): addi, add, sub, sw, lw, slt, beq, nop y j.
- `MIPS_Top_P2_tb` ejecuta el **programa 2** (`programa2.txt`): un bucle que suma 5+4+3+2+1 con `bgtz`, mas andi, ori, and, or, nor, slti con numero negativo, bne, sw y j.
- Entre los dos programas se ejecutan las 17 instrucciones del set.
