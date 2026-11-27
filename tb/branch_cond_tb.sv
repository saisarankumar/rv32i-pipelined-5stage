`timescale 1ns / 1ps

module branch_cond_tb;

    logic [2:0] funct3;
    logic zero, alu_lsb, branch_taken;

    branch_cond branch_cond_dut (
        .funct3(funct3),
        .zero(zero),
        .alu_lsb(alu_lsb),
        .branch_taken(branch_taken)
    );

    initial begin
        funct3 = 3'b000;
        alu_lsb = 1;
        zero = 0;
        #10;
        assert (branch_taken == 1'b0)
            else $error("BEQ FAILED: alu_lsb=%b zero=%b expected=0 got=%b", alu_lsb, zero, branch_taken);
        $display("BEQ: branch_taken=%b", branch_taken);

        funct3 = 3'b001;
        zero = 0;
        #10;
        assert (branch_taken == 1'b1)
            else $error("BNQ FAILED: alu_lsb=%b zero=%b expected=1 got=%b", alu_lsb, zero, branch_taken);
        $display("BNQ: branch_taken=%b", branch_taken);

        funct3 = 3'b100;
        alu_lsb = 1;
        #10;
        assert (branch_taken == 1'b1)
            else $error("BLT FAILED: alu_lsb=%b zero=%b expected=1 got=%b", alu_lsb, zero, branch_taken);
        $display("BLT: branch_taken=%b", branch_taken);

        funct3 = 3'b101;
        alu_lsb = 1;
        #10;
        assert (branch_taken == 1'b0)
            else $error("BGE FAILED: alu_lsb=%b zero=%b expected=0 got=%b", alu_lsb, zero, branch_taken);
        $display("BGE: branch_taken=%b", branch_taken);

        funct3 = 3'b110;
        alu_lsb = 1;
        #10;
        assert (branch_taken == 1'b1)
            else $error("BLTU FAILED: alu_lsb=%b zero=%b expected=1 got=%b", alu_lsb, zero, branch_taken);
        $display("BLTU: branch_taken=%b", branch_taken);

        funct3 = 3'b111;
        alu_lsb = 1;
        #10;
        assert (branch_taken == 1'b0)
            else $error("BGEU FAILED: alu_lsb=%b zero=%b expected=0 got=%b", alu_lsb, zero, branch_taken);
        $display("BGEU: branch_taken=%b", branch_taken);

        // BLT, false case
        funct3 = 3'b100;
        alu_lsb = 0;
        #10;
        assert (branch_taken == 1'b0)
            else $error("BLT(false) FAILED: alu_lsb=%b expected=0 got=%b", alu_lsb, branch_taken);
        $display("BLT(false): branch_taken=%b", branch_taken);

        // BGE, false case (i.e. alu_lsb=0 should make BGE take the branch)
        funct3 = 3'b101;
        alu_lsb = 0;
        #10;
        assert (branch_taken == 1'b1)
            else $error("BGE(false-alu_lsb) FAILED: alu_lsb=%b expected=1 got=%b", alu_lsb, branch_taken);
        $display("BGE(false-alu_lsb): branch_taken=%b", branch_taken);
    end

    initial begin
        $dumpfile("sim/branch_cond/branch_cond_waves.vcd");
        $dumpvars(0, branch_cond_tb);
    end

endmodule