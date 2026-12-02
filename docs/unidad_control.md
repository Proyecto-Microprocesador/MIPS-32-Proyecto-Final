# Unidad de Control (Sprint 4)

Entrada: `op` = instrucción[31:26]. Extiende las tablas de las diapositivas 19 y 24
(solo R, lw, sw y beq) a las 17 instrucciones del proyecto. Las casillas "X" de las
diapositivas se dejan en 0 para simplificar.

| Instrucción | op | RegDst | ALUSrc | MemtoReg | RegWrite | MemRead | MemWrite | Branch | BranchNE | BranchGTZ | Jump | ZeroExt | ALUOp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| tipo R (add, sub, and, or, nor, slt, nop) | 000000 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 010 |
| lw   | 100011 | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 000 |
| sw   | 101011 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 000 |
| addi | 001000 | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 000 |
| andi | 001100 | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 011 |
| ori  | 001101 | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 100 |
| slti | 001010 | 0 | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 101 |
| beq  | 000100 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 001 |
| bne  | 000101 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 001 |
| bgtz | 000111 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 001 |
| j    | 000010 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 000 |

## Señales nuevas respecto a las diapositivas
- **BranchNE, BranchGTZ**: indican bne y bgtz.
- **Jump**: selecciona la dirección de salto en el Mux5.
- **ZeroExt**: 1 en `andi` y `ori`; selecciona el extensor de ceros en lugar del de signo.
- **ALUOp de 3 bits** (ver `alu_control.md`).

## Lógica de salto (`LogicaSalto`)
Reemplaza la compuerta AND del datapath. Su salida `PCSrc` controla el Mux4:

```
PCSrc = (Branch & Zero) | (BranchNE & ~Zero) | (BranchGTZ & ~Zero & ~ALUOut[31])
```

- `beq` salta si los registros son iguales (Zero = 1).
- `bne` salta si son distintos (Zero = 0).
- `bgtz` tiene rt = 0, así que la ALU calcula rs - 0 = rs; salta si rs no es 0 y no es negativo.

## Sobre nop
`nop` es la palabra `0x00000000`, que se decodifica como tipo R. Escribiría el resultado en `$0`,
pero el Banco de Registros ignora cualquier escritura en `$0`, así que no hace falta lógica extra.
