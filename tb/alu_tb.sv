`timescale 1ns/ 1ps

module alu_tb;

    logic [31:0] A, B;
    logic [3:0] alu_ctrl;
    logic [31:0] result;
    logic zero;

    alu alu_dut ( // Design Under Test
        .A(A),
        .B(B),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    wire [4:0] shamt = B[4:0];

    initial begin
        // ADD
        A = 10;
        B = 20;
        alu_ctrl = 4'b0000;
        #10;
        assert (result == (A + B))
            else $error("ADD FAILED: A=%h B=%h expected=%h got=%h", A, B, (A + B), result);
        $display("ADD: %0d", result);

        // SUB
        A = 20;
        B = 10;
        alu_ctrl = 4'b0001;
        #10;
        assert (result == (A - B))
            else $error("SUB FAILED: A=%h B=%h expected=%h got=%h", A, B, (A - B), result);
        $display("SUB: %0d", result);

        // AND
        A = 32'hF0F0_FFFF;
        B = 32'h0F0F_FFFF;
        alu_ctrl = 4'b0010;
        #10;
        assert (result == (A & B))
            else $error("AND FAILED: A=%h B=%h expected=%h got=%h", A, B, (A & B), result);
        $display("AND: %h", result);

        // OR
        A = 32'hF0F0_0000;
        B = 32'h0F0F_FFFF;
        alu_ctrl = 4'b0011;
        #10;
        assert (result == (A | B))
            else $error("OR FAILED: A=%h B=%h expected=%h got=%h", A, B, (A | B), result);
        $display("OR:  %h", result);

        // XOR
        A = 32'hFFFF_0000;
        B = 32'h00FF_FF00;
        alu_ctrl = 4'b0100;
        #10;
        assert (result == (A ^ B))
            else $error("XOR FAILED: A=%h B=%h expected=%h got=%h", A, B, (A ^ B), result);
        $display("XOR: %h", result);

        // SLL (Shift Left Logical)
        A = 32'h0000_0001;
        B = 4; // Shift left by 4 bits
        alu_ctrl = 4'b0101;
        #10;
        assert (result == (A << shamt))
            else $error("SLL FAILED: A=%h B=%h expected=%h got=%h", A, B, (A << shamt), result);
        $display("SLL: %h", result);

        // SRL (Shift Right Logical)
        A = 32'h8000_0000;
        B = 4; // Zero-fills from the left
        alu_ctrl = 4'b0110;
        #10;
        assert (result == (A >> shamt))
            else $error("SRL FAILED: A=%h B=%h expected=%h got=%h", A, B, (A >> shamt), result);
        $display("SRL: %h", result);

        // SRA (Shift Right Arithmetic)
        A = 32'h8000_0000; // Negative number (MSB = 1)
        B = 4; // Sign-extends 1s from the left
        alu_ctrl = 4'b0111;
        #10;
        assert (result == ($signed(A) >>> shamt))
            else $error("SRA FAILED: A=%h B=%h expected=%h got=%h", A, B, ($signed(A) >>> shamt), result);
        $display("SRA: %h", result);

        // SLT (Set Less Than - Signed)
        A = -10;
        B = 5;
        alu_ctrl = 4'b1000;
        #10;
        assert (result == ($signed(A) < $signed(B)) ? 32'd1 : 32'd0)
            else $error("SLT FAILED: A=%h B=%h expected=%h got=%h", A, B, (($signed(A) < $signed(B)) ? 32'd1 : 32'd0), result);
        $display("SLT (Signed): %0d", result); // Expected: 1 (-10 < 5)

        // SLTU (Set Less Than - Unsigned)
        A = -10; // Treated as 32'hFFFF_FFF6 (very large positive unsigned integer)
        B = 5;
        alu_ctrl = 4'b1001;
        #10;
        assert (result == ((A < B) ? 32'd1 : 32'd0))
            else $error("SLTU FAILED: A=%h B=%h expected=%h got=%h", A, B, ((A < B) ? 32'd1 : 32'd0), result);
        $display("SLTU (Unsigned): %0d", result); // Expected: 0

        $finish;
    end

    initial begin
        $dumpfile("sim/alu/alu_waves.vcd");
        $dumpvars(0, alu_tb);
    end

endmodule