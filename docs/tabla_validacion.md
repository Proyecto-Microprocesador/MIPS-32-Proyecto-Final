# Tabla de validación

Cada caso se ejecuta **una instrucción a la vez** con `tb/MIPS_Top_Casos_tb.v`, partiendo del estado inicial documentado
(`programas/registros.txt` en ceros, `programas/datos.txt` y los valores indicados en la columna *Estado inicial*).
Resultados obtenidos en simulación; el archivo `validacion_resultados.csv` que genera el testbench contiene los mismos datos.

**Controles** (en este orden): `RegDst ALUSrc MemtoReg RegWrite MemRead MemWrite Branch BranchNE BranchGTZ Jump ZeroExt | ALUOp | ALUctl`.
**Resp.** indica quién del equipo explica ese caso en la defensa. **Obl.** marca las 13 instrucciones obligatorias; los demás casos son extras o variantes.
En cada caso también se verificó el **siguiente PC** y que **ningún otro registro cambió**.

| # | Resp. | Obl. | Instrucción | Código máquina (hex / binario) | PC inicial | Estado inicial | Controles esperados | Verifica | Esperado | Observado | ALUOut | PC siguiente | Resultado |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Sibilina | Sí | `add $t2, $t0, $t1` | `0x01095020`<br>000000 01000 01001 01010 00000 100000 | 0 | $t0=5 $t1=3 | 1 0 0 1 0 0 0 0 0 0 0 010 0010 ✓ | $10 | 8 | 8 | 8 | 4 | **PASS** |
| 2 | Sibilina | Sí | `sub $t2, $t0, $t1` | `0x01095022`<br>000000 01000 01001 01010 00000 100010 | 0 | $t0=5 $t1=3 | 1 0 0 1 0 0 0 0 0 0 0 010 0110 ✓ | $10 | 2 | 2 | 2 | 4 | **PASS** |
| 3 | Sibilina | Sí | `sub $t2, $t0, $t1` | `0x01095022`<br>000000 01000 01001 01010 00000 100010 | 0 | $t0=3 $t1=5 (resultado negativo) | 1 0 0 1 0 0 0 0 0 0 0 010 0110 ✓ | $10 | -2 | -2 | 4294967294 | 4 | **PASS** |
| 4 | Sibilina | Sí | `slt $t2, $t0, $t1` | `0x0109502A`<br>000000 01000 01001 01010 00000 101010 | 0 | $t0=3 $t1=5 (verdadera) | 1 0 0 1 0 0 0 0 0 0 0 010 0111 ✓ | $10 | 1 | 1 | 1 | 4 | **PASS** |
| 5 | Sibilina | Sí | `slt $t2, $t0, $t1` | `0x0109502A`<br>000000 01000 01001 01010 00000 101010 | 0 | $t0=5 $t1=3 (falsa) | 1 0 0 1 0 0 0 0 0 0 0 010 0111 ✓ | $10 | 0 | 0 | 0 | 4 | **PASS** |
| 6 | Sibilina | Sí | `slt $t2, $t0, $t1` | `0x0109502A`<br>000000 01000 01001 01010 00000 101010 | 0 | $t0=-1 $t1=1 (con signo) | 1 0 0 1 0 0 0 0 0 0 0 010 0111 ✓ | $10 | 1 | 1 | 1 | 4 | **PASS** |
| 7 | Sibilina | Sí | `or $t2, $t0, $t1` | `0x01095025`<br>000000 01000 01001 01010 00000 100101 | 0 | $t0=0x0F0F $t1=0x00FF | 1 0 0 1 0 0 0 0 0 0 0 010 0001 ✓ | $10 | 4095 | 4095 | 4095 | 4 | **PASS** |
| 8 | Sibilina | Sí | `and $t2, $t0, $t1` | `0x01095024`<br>000000 01000 01001 01010 00000 100100 | 0 | $t0=0x0F0F $t1=0x00FF | 1 0 0 1 0 0 0 0 0 0 0 010 0000 ✓ | $10 | 15 | 15 | 15 | 4 | **PASS** |
| 9 | Sibilina | Extra | `nor $t2, $t0, $t1` | `0x01095027`<br>000000 01000 01001 01010 00000 100111 | 0 | $t0=0x0F0F $t1=0x00FF (extra) | 1 0 0 1 0 0 0 0 0 0 0 010 1100 ✓ | $10 | -4096 | -4096 | 4294963200 | 4 | **PASS** |
| 10 | Kevin | Sí | `addi $t1, $t0, 7` | `0x21090007`<br>001000 01000 01001 0000000000000111 | 0 | $t0=5 | 0 1 0 1 0 0 0 0 0 0 0 000 0010 ✓ | $9 | 12 | 12 | 12 | 4 | **PASS** |
| 11 | Kevin | Sí | `addi $t1, $t0, -8` | `0x2109FFF8`<br>001000 01000 01001 1111111111111000 | 0 | $t0=5 (inmediato negativo) | 0 1 0 1 0 0 0 0 0 0 0 000 0010 ✓ | $9 | -3 | -3 | 4294967293 | 4 | **PASS** |
| 12 | Kevin | Sí | `slti $t1, $t0, 10` | `0x2909000A`<br>001010 01000 01001 0000000000001010 | 0 | $t0=4 (verdadera) | 0 1 0 1 0 0 0 0 0 0 0 101 0111 ✓ | $9 | 1 | 1 | 1 | 4 | **PASS** |
| 13 | Kevin | Sí | `slti $t1, $t0, 10` | `0x2909000A`<br>001010 01000 01001 0000000000001010 | 0 | $t0=20 (falsa) | 0 1 0 1 0 0 0 0 0 0 0 101 0111 ✓ | $9 | 0 | 0 | 0 | 4 | **PASS** |
| 14 | Kevin | Sí | `slti $t1, $t0, -1` | `0x2909FFFF`<br>001010 01000 01001 1111111111111111 | 0 | $t0=-5 (inmediato negativo) | 0 1 0 1 0 0 0 0 0 0 0 101 0111 ✓ | $9 | 1 | 1 | 1 | 4 | **PASS** |
| 15 | Kevin | Sí | `andi $t1, $t0, 0x00FF` | `0x310900FF`<br>001100 01000 01001 0000000011111111 | 0 | $t0=0x00001234 | 0 1 0 1 0 0 0 0 0 0 1 011 0000 ✓ | $9 | 52 | 52 | 52 | 4 | **PASS** |
| 16 | Kevin | Sí | `andi $t1, $t0, 0x8001` | `0x31098001`<br>001100 01000 01001 1000000000000001 | 0 | $t0=0xFFFFFFFF (bit 15 = 1) | 0 1 0 1 0 0 0 0 0 0 1 011 0000 ✓ | $9 | 32769 | 32769 | 32769 | 4 | **PASS** |
| 17 | Kevin | Sí | `ori $t1, $t0, 0x00F0` | `0x350900F0`<br>001101 01000 01001 0000000011110000 | 0 | $t0=0x00000F00 | 0 1 0 1 0 0 0 0 0 0 1 100 0001 ✓ | $9 | 4080 | 4080 | 4080 | 4 | **PASS** |
| 18 | Kevin | Sí | `ori $t1, $t0, 0x8000` | `0x35098000`<br>001101 01000 01001 1000000000000000 | 0 | $t0=0x00000001 (bit 15 = 1) | 0 1 0 1 0 0 0 0 0 0 1 100 0001 ✓ | $9 | 32769 | 32769 | 32769 | 4 | **PASS** |
| 19 | Diego | Sí | `lw $t1, 8($t0)` | `0x8D090008`<br>100011 01000 01001 0000000000001000 | 0 | $t0=20; mem[28]=609 | 0 1 1 1 1 0 0 0 0 0 0 000 0010 ✓ | $9 | 609 | 609 | 28 | 4 | **PASS** |
| 20 | Diego | Sí | `lw $t1, -4($t0)` | `0x8D09FFFC`<br>100011 01000 01001 1111111111111100 | 0 | $t0=24; mem[20]=500 (offset negativo) | 0 1 1 1 1 0 0 0 0 0 0 000 0010 ✓ | $9 | 500 | 500 | 20 | 4 | **PASS** |
| 21 | Diego | Sí | `sw $t1, 12($t0)` | `0xAD09000C`<br>101011 01000 01001 0000000000001100 | 0 | $t0=40 $t1=777 | 0 1 0 0 0 1 0 0 0 0 0 000 0010 ✓ | mem[52] | 777 | 777 | 52 | 4 | **PASS** |
| 22 | Diego | Sí | `sw $t1, 0($t0)` | `0xAD090000`<br>101011 01000 01001 0000000000000000 | 0 | $t0=20 $t1=1234; mem[20]=500 | 0 1 0 0 0 1 0 0 0 0 0 000 0010 ✓ | mem[20] | 1234 | 1234 | 20 | 4 | **PASS** |
| 23 | Hector | Sí | `beq $t0, $t1, 3` | `0x11090003`<br>000100 01000 01001 0000000000000011 | 16 | $t0=7 $t1=7; PC=16 (tomado) | 0 0 0 0 0 0 1 0 0 0 0 001 0110 ✓ | PC siguiente | 32 | 32 | 0 | 32 | **PASS** |
| 24 | Hector | Sí | `beq $t0, $t1, 3` | `0x11090003`<br>000100 01000 01001 0000000000000011 | 16 | $t0=7 $t1=8; PC=16 (no tomado) | 0 0 0 0 0 0 1 0 0 0 0 001 0110 ✓ | PC siguiente | 20 | 20 | 4294967295 | 20 | **PASS** |
| 25 | Hector | Sí | `beq $t0, $t1, -3` | `0x1109FFFD`<br>000100 01000 01001 1111111111111101 | 40 | $t0=7 $t1=7; PC=40 (offset negativo) | 0 0 0 0 0 0 1 0 0 0 0 001 0110 ✓ | PC siguiente | 32 | 32 | 0 | 32 | **PASS** |
| 26 | Hector | Sí | `j 25` | `0x08000019`<br>000010 00000000000000000000011001 | 16 | PC=16 | 0 0 0 0 0 0 0 0 0 1 0 000 0010 ✓ | PC siguiente | 100 | 100 | 0 | 100 | **PASS** |
| 27 | Hector | Sí | `j 25` | `0x08000019`<br>000010 00000000000000000000011001 | 268435472 | PC=0x10000010 (4 bits altos = 1) | 0 0 0 0 0 0 0 0 0 1 0 000 0010 ✓ | PC siguiente | 268435556 | 268435556 | 0 | 268435556 | **PASS** |
| 28 | Hector | Sí | `add $zero, $t0, $t1` | `0x01090020`<br>000000 01000 01001 00000 00000 100000 | 0 | $t0=5 $t1=3 (escribe en $0) | 1 0 0 1 0 0 0 0 0 0 0 010 0010 ✓ | $0 | 0 | 0 | 8 | 4 | **PASS** |
| 29 | Hector | Extra | `bne $t0, $t1, 2` | `0x15090002`<br>000101 01000 01001 0000000000000010 | 8 | $t0=1 $t1=2; PC=8 (tomado, extra) | 0 0 0 0 0 0 0 1 0 0 0 001 0110 ✓ | PC siguiente | 20 | 20 | 4294967295 | 20 | **PASS** |
| 30 | Hector | Extra | `bne $t0, $t1, 2` | `0x15090002`<br>000101 01000 01001 0000000000000010 | 8 | $t0=2 $t1=2; PC=8 (no tomado, extra) | 0 0 0 0 0 0 0 1 0 0 0 001 0110 ✓ | PC siguiente | 12 | 12 | 0 | 12 | **PASS** |
| 31 | Hector | Extra | `bgtz $t0, 2` | `0x1D000002`<br>000111 01000 00000 0000000000000010 | 8 | $t0=5; PC=8 (tomado, extra) | 0 0 0 0 0 0 0 0 1 0 0 001 0110 ✓ | PC siguiente | 20 | 20 | 5 | 20 | **PASS** |
| 32 | Hector | Extra | `bgtz $t0, 2` | `0x1D000002`<br>000111 01000 00000 0000000000000010 | 8 | $t0=0; PC=8 (no tomado, extra) | 0 0 0 0 0 0 0 0 1 0 0 001 0110 ✓ | PC siguiente | 12 | 12 | 0 | 12 | **PASS** |
| 33 | Hector | Extra | `bgtz $t0, 2` | `0x1D000002`<br>000111 01000 00000 0000000000000010 | 8 | $t0=-5; PC=8 (no tomado, extra) | 0 0 0 0 0 0 0 0 1 0 0 001 0110 ✓ | PC siguiente | 12 | 12 | 4294967291 | 12 | **PASS** |
| 34 | Hector | Extra | `nop` | `0x00000000`<br>000000 00000 00000 00000 00000 000000 | 12 | PC=12 (extra) | 1 0 0 1 0 0 0 0 0 0 0 010 0000 ✓ | PC siguiente | 16 | 16 | 0 | 16 | **PASS** |

**Cobertura de las 13 obligatorias:** add, sub, slt, or, and, addi, slti, andi, ori, sw, lw, beq y j.
**Casos solicitados por el documento:** beq tomado y no tomado, comparación verdadera y falsa, escritura en `$zero`, andi y ori con bit 15 en 1, addi y slti con inmediato negativo, dirección y contenido en lw y sw, siguiente PC en beq y j.
