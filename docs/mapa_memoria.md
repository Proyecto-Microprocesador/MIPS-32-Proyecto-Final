# Mapa de memoria y direccionamiento (Sprint 2)

## Memoria de Instrucciones
- 256 palabras de 32 bits, se carga de `instrucciones.txt` (una instrucción binaria por línea).
- El PC trabaja en **bytes** (0, 4, 8, ...). La memoria usa `Dir[9:2]`, es decir PC/4.
- Lo que no está en el archivo vale 0, que se interpreta como `nop`.

## Banco de Registros
- 32 registros de 32 bits. Lectura combinacional, escritura en flanco de subida con `RegWrite = 1`.
- `$0` siempre vale 0 aunque se intente escribir en él.

## Memoria de Datos
- 256 palabras de 32 bits, se carga de `datos.txt`.
- Se direcciona **por palabra**: dirección = `$rs + offset`, igual que el ejemplo de las diapositivas 26 y 27
  (por ejemplo `lw $t, 0($15)` con `$15 = 20` lee el dato de la dirección 20 = 500).
- Si el maestro quiere direccionamiento por byte, se cambia `Direccion[7:0]` por `Direccion[9:2]` en `MemoriaDatos.v`.

## Programa de prueba actual (`programas/instrucciones.txt`)

| PC | Instrucción | Qué comprueba |
|---|---|---|
| 0  | `addi $t0, $zero, 5`  | inmediato positivo |
| 4  | `addi $t1, $zero, 3`  | |
| 8  | `add  $t2, $t0, $t1`  | tipo R, $t2 = 8 |
| 12 | `sub  $t3, $t0, $t1`  | $t3 = 2 |
| 16 | `sw   $t2, 20($zero)` | escritura en memoria de datos |
| 20 | `lw   $t4, 20($zero)` | lectura, $t4 = 8 |
| 24 | `slt  $t5, $t1, $t0`  | $t5 = 1 |
| 28 | `beq  $t2, $t4, 1`    | iguales: salta la instrucción siguiente |
| 32 | `addi $t6, $zero, 99` | NO debe ejecutarse |
| 36 | `nop`                 | |
| 40 | `j    0`              | regresa al inicio |
Organización y precarga de las memorias
Memoria de Instrucciones (`MemoriaInstrucciones`)
256 palabras de 32 bits. Se precarga con `$readmemb` desde `instrucciones.txt` (o `programa2.txt`): una instrucción binaria por línea.
El PC es una dirección de byte alineada a 4 (0, 4, 8, ...) y avanza PC + 4. Como la memoria guarda palabras de 32 bits, el índice es PC / 4, es decir `PC[9:2]`.
Lo que el archivo no llena vale 0, que se interpreta como `nop`.
Banco de Registros (`BancoRegistros`)
32 registros de 32 bits. Se precarga con `$readmemb` desde `registros.txt` (una línea por registro, `$0` a `$31`).
Lectura combinacional; escritura en el flanco de subida de CLK con `RegWrite = 1`.
`$0` siempre vale 0 y descarta cualquier escritura.
Memoria de Datos (`MemoriaDatos`)
256 palabras de 32 bits. Se precarga con `$readmemb` desde `datos.txt`.
`lw` y `sw` calculan una dirección de byte = `$rs` + offset (con signo). Se usan solo direcciones alineadas a 4; el índice de la palabra es `Direccion[9:2]` (dirección 20 → palabra 5).
Escritura (`sw`) en el flanco de subida de CLK con `MemWrite = 1`; lectura combinacional con `MemRead = 1`.
Contenido inicial (`datos.txt`, bases B de la diapositiva 26): dirección 20 = 500, 24 = 780, 28 = 609.
Actualización de estado
En el modelo monociclo, el PC, el Banco de Registros y la Memoria de Datos se actualizan en el flanco de subida del reloj. Todo lo demás es lógica combinacional.
Extensión del inmediato
Con signo (`ExtensorSigno`): `addi`, `slti`, desplazamiento de `lw` y `sw`, y offset de `beq`, `bne` y `bgtz`.
Con ceros (`ExtensorCero`): `andi` y `ori`. La señal `ZeroExt` de la Unidad de Control elige el extensor (`MuxExt`).
Programa de prueba 1 (`programas/instrucciones.txt`)
PC	Instrucción	Qué comprueba
0	`addi $t0, $zero, 5`	inmediato positivo
4	`addi $t1, $zero, 3`	
8	`add  $t2, $t0, $t1`	tipo R, $t2 = 8
12	`sub  $t3, $t0, $t1`	$t3 = 2
16	`sw   $t2, 20($zero)`	escribe en la dirección de byte 20 (palabra 5)
20	`lw   $t4, 20($zero)`	lectura, $t4 = 8
24	`slt  $t5, $t1, $t0`	$t5 = 1
28	`beq  $t2, $t4, 1`	iguales: salta la instrucción siguiente
32	`addi $t6, $zero, 99`	NO debe ejecutarse
36	`nop`	
40	`j    0`	regresa al inicio
