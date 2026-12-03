`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////
// Extensor de ceros
// Convierte el inmediato de 16 bits [15:0] a 32 bits rellenando con CEROS los
// 16 bits superiores. Lo usan andi y ori (el documento de especificaciones pide
// extension con ceros para estas dos instrucciones).
//   0x8001 -> 0x00008001      (el extensor de signo daria 0xFFFF8001)
//////////////////////////////////////////////////////////////////////////////
module ExtensorCero(
	input  [15:0] in,
	output [31:0] out
);

assign out = {16'd0, in};

endmodule
