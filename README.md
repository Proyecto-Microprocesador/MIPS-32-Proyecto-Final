# Microprocesador MIPS de 32 bits (monociclo)

Proyecto final de **Arquitectura de Computadoras – Informática** (2026B)
Universidad de Guadalajara – CUCEI – División de Electrónica y Computación
Profesor: Jorge Ernesto Lopez Arce Delgado

## Equipo

| Integrante | Rol |
|---|---|
| Hector Manuel Rios Avalos (Integrante 1) | Líder, integración (`MIPS_Top`) y testbench por casos |
| Kevin Ivan Castro Nieves (Integrante 2) | Banco de registros, extensores y pruebas de tipo I |
| Diego Ramirez Sanchez (Integrante 3) | ALU, memoria de datos y pruebas de `lw` y `sw` |
| Sibilina Alejandra Julian Ramirez (Integrante 4) | Unidad de control, ALU Control y pruebas de tipo R |

## Descripción

Microprocesador MIPS de 32 bits de **un solo ciclo** (monociclo) descrito en Verilog y simulado en ModelSim. Cada bloque del datapath es un
módulo con su propio testbench; `MIPS_Top` los conecta siguiendo el datapath de la diapositiva 17. Se reutilizaron módulos hechos en clase
(`MIPSALU` y el estilo de las memorias y testbenches).

## Instrucciones soportadas

| Formato | **13 obligatorias** | Extras |
|---|---|---|
| R | `add`, `sub`, `slt`, `or`, `and` | `nor`, `nop` |
| I | `addi`, `slti`, `andi`, `ori`, `sw`, `lw`, `beq` | `bne`, `bgtz` |
| J | `j` | |

Detalle en [`docs/tabla_instrucciones.md`](docs/tabla_instrucciones.md).

## Estructura del repositorio

```
├── README.md
├── src/          módulos Verilog (.v)
├── tb/           testbenches (nombre_tb.v)
├── docs/         instrucciones, memorias, control, tabla de validación, resultados
├── programas/    programas de prueba y archivos de inicialización (.txt en binario)
└── Sitio_Web/    reporte técnico (página web)
```

## Herramientas y dependencias

| Herramienta | Versión | Uso |
|---|---|---|
| ModelSim | 2020.1 | Simulación y formas de onda |
| Icarus Verilog (opcional) | 12.0 | Verificación por línea de comandos de los mismos testbenches |

No se usan librerías externas. Solo se necesitan los archivos de `src/`, el testbench y los `.txt` de `programas/`.

## Cómo reproducir las simulaciones (ModelSim)

1. Crear un proyecto en una carpeta que contenga los archivos de `programas/`: `instrucciones.txt`, `programa2.txt`, `datos.txt` y `registros.txt`.
2. Agregar todos los archivos de `src/` y el testbench a probar (`tb/`) y compilar (Compile All).
3. Simulate → Start Simulation, elegir el testbench y ejecutar `run -all`.
4. Al final de la consola debe aparecer `TODO PASS`. Si hay un `FAIL`, la línea indica qué caso falló.

| Testbench | Qué comprueba |
|---|---|
| `MIPS_Top_Casos_tb` | **Una instrucción a la vez** desde el estado inicial documentado (34 casos). Escribe `validacion_resultados.csv` |
| `MIPS_Top_tb` | Programa 1 (`instrucciones.txt`): add, sub, addi, sw, lw, slt, beq, nop, j |
| `MIPS_Top_P2_tb` | Programa 2 (`programa2.txt`): bucle con bgtz, andi, ori, and, or, nor, slti, bne, j |
| El resto (`*_tb.v`) | Un testbench por módulo |

**Estado inicial editable:** `registros.txt` (32 registros, uno por línea), `datos.txt` (memoria de datos) y los programas (`instrucciones.txt`,
`programa2.txt`). Para probar una variante basta con cambiar una línea y volver a simular. Para correr otro programa se cambia el parámetro `ROM_FILE` de `MIPS_Top`.

## Decisiones de diseño

- El PC es una dirección de byte alineada a 4; la memoria de instrucciones guarda palabras de 32 bits y se indexa con PC/4.
- `lw` y `sw` usan dirección de byte alineada a 4 (índice `Direccion[9:2]`).
- `andi` y `ori` extienden con ceros (`ExtensorCero`, señal `ZeroExt`); el resto de los inmediatos, con signo.
- ALUOp de 3 bits y código de ALU de 4 bits; `slt` y `slti` comparan con signo.
- PC, Banco de Registros y Memoria de Datos se actualizan en el flanco de subida del reloj.

No se incluyen instrucciones de desplazamiento ni excepciones.

## Avance por sprint

- [x] **Sprint 1** – Organización del repo y módulos básicos
- [x] **Sprint 2** – Memorias y Banco de Registros
- [x] **Sprint 3** – ALU y ALU Control
- [x] **Sprint 4** – Unidad de Control
- [x] **Sprint 5** – Integración (`MIPS_Top`) y programas de prueba
- [x] **Sprint 6** – Ajustes al documento de especificaciones: extensión con ceros, memoria por bytes, registros inicializables y pruebas por instrucción

## Documentación (`docs/`)

- [`tabla_instrucciones.md`](docs/tabla_instrucciones.md) – set de instrucciones y obligatorias
- [`tabla_validacion.md`](docs/tabla_validacion.md) – validación caso por caso (código máquina, controles, esperado y observado)
- [`mapa_memoria.md`](docs/mapa_memoria.md) – organización y precarga de las memorias
- [`alu_control.md`](docs/alu_control.md) – ALUOp, funct y ALU
- [`unidad_control.md`](docs/unidad_control.md) – señales de control y lógica de salto
- [`datapath.md`](docs/datapath.md) – conexiones de `MIPS_Top`
- [`resultados_pruebas.md`](docs/resultados_pruebas.md) – resultados de todos los testbenches

## Sitio web
- https://mips-32-proyecto-final.vercel.app/
