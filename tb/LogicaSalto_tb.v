`timescale 1ns/1ps

module LogicaSalto_tb;

reg  Branch, BranchNE, BranchGTZ, Zero, Signo;
wire PCSrc;

LogicaSalto uut(.Branch(Branch), .BranchNE(BranchNE), .BranchGTZ(BranchGTZ),
                .Zero(Zero), .Signo(Signo), .PCSrc(PCSrc));

integer errores = 0, total = 0;

// tipo: 0 = ninguna, 1 = beq, 2 = bne, 3 = bgtz
task chequea(input [1:0] tipo, input z, input s, input esp, input [255:0] nombre);
	begin
		Branch = (tipo == 1); BranchNE = (tipo == 2); BranchGTZ = (tipo == 3);
		Zero = z; Signo = s; #10;
		total = total + 1;
		if (PCSrc === esp)
			$display("PASS %0s | Zero=%b Signo=%b | PCSrc=%b", nombre, Zero, Signo, PCSrc);
		else begin
			$display("FAIL %0s | Zero=%b Signo=%b | PCSrc=%b (esp %b)", nombre, Zero, Signo, PCSrc, esp);
			errores = errores + 1;
		end
	end
endtask

initial begin
	$dumpfile("LogicaSalto_tb.vcd"); $dumpvars(0, LogicaSalto_tb);

	chequea(0, 1, 0, 0, "sin salto (Zero=1)     ");
	chequea(0, 0, 0, 0, "sin salto (Zero=0)     ");

	chequea(1, 1, 0, 1, "beq  iguales -> salta  ");
	chequea(1, 0, 0, 0, "beq  distintos         ");

	chequea(2, 0, 0, 1, "bne  distintos -> salta");
	chequea(2, 1, 0, 0, "bne  iguales           ");

	chequea(3, 0, 0, 1, "bgtz rs > 0 -> salta   ");
	chequea(3, 1, 0, 0, "bgtz rs = 0            ");
	chequea(3, 0, 1, 0, "bgtz rs < 0            ");

	$display("---- LogicaSalto_tb: %0d casos, %0d errores -> %0s", total, errores, errores==0 ? "TODO PASS" : "HAY FAIL");
	$finish;
end

endmodule
