// Code your testbench here
module tb;

    reg clk1, clk2;
    integer i;

    pipe_MIPS32 dut(.clk1(clk1), .clk2(clk2));

    initial clk1 = 0;
    initial clk2 = 0;
    always #5 clk1 = ~clk1;
    always #5 clk2 = ~clk2;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        // Initialise processor
        dut.HALTED       = 0;
        dut.PC           = 0;
        dut.TAKEN_BRANCH = 0;

        // Initialise pipeline registers to safe values
        dut.IF_ID_IR     = 0;
        dut.IF_ID_NPC    = 0;
        dut.ID_EX_IR     = 0;
        dut.ID_EX_NPC    = 0;
        dut.ID_EX_A      = 0;
        dut.ID_EX_B      = 0;
        dut.ID_EX_Imm    = 0;
        dut.ID_EX_type   = 3'b000;
        dut.EX_MEM_IR    = 0;
        dut.EX_MEM_ALUOut= 0;
        dut.EX_MEM_B     = 0;
        dut.EX_MEM_cond  = 0;
        dut.EX_MEM_type  = 3'b000;
        dut.MEM_WB_IR    = 0;
        dut.MEM_WB_ALUOut= 0;
        dut.MEM_WB_LMD   = 0;
        dut.MEM_WB_type  = 3'b000;

        // Initialise registers and memory
        for (i = 0; i < 32;   i = i + 1) dut.Reg[i] = 32'd0;
        for (i = 0; i < 1024; i = i + 1) dut.Mem[i] = 32'd0;

        // Load register values
        dut.Reg[1] = 32'd10;
        dut.Reg[2] = 32'd20;
        dut.Reg[3] = 32'd5;
        dut.Reg[7] = 32'd100;

        // NOP = ADD R0, R0, R0
        // 3 NOPs after each instruction to clear pipeline hazards

        // ADD R4, R1, R2  -- R4 = 30
        dut.Mem[0]  = {6'b000000, 5'd1,  5'd2,  5'd4,  5'd0, 6'd0};
        dut.Mem[1]  = 32'd0; // NOP
        dut.Mem[2]  = 32'd0; // NOP
        dut.Mem[3]  = 32'd0; // NOP

        // SUB R5, R2, R1  -- R5 = 10
        dut.Mem[4]  = {6'b000001, 5'd2,  5'd1,  5'd5,  5'd0, 6'd0};
        dut.Mem[5]  = 32'd0; // NOP
        dut.Mem[6]  = 32'd0; // NOP
        dut.Mem[7]  = 32'd0; // NOP

        // MUL R6, R1, R3  -- R6 = 50
        dut.Mem[8]  = {6'b000101, 5'd1,  5'd3,  5'd6,  5'd0, 6'd0};
        dut.Mem[9]  = 32'd0; // NOP
        dut.Mem[10] = 32'd0; // NOP
        dut.Mem[11] = 32'd0; // NOP

        // OR R8, R1, R3   -- R8 = 15
        dut.Mem[12] = {6'b000011, 5'd1,  5'd3,  5'd8,  5'd0, 6'd0};
        dut.Mem[13] = 32'd0; // NOP
        dut.Mem[14] = 32'd0; // NOP
        dut.Mem[15] = 32'd0; // NOP

        // SLT R9, R1, R2  -- R9 = 1
        dut.Mem[16] = {6'b000100, 5'd1,  5'd2,  5'd9,  5'd0, 6'd0};
        dut.Mem[17] = 32'd0; // NOP
        dut.Mem[18] = 32'd0; // NOP
        dut.Mem[19] = 32'd0; // NOP

        // ADDI R10, R1, 100 -- R10 = 110
        dut.Mem[20] = {6'b001010, 5'd1,  5'd10, 16'd100};
        dut.Mem[21] = 32'd0; // NOP
        dut.Mem[22] = 32'd0; // NOP
        dut.Mem[23] = 32'd0; // NOP

        // SUBI R10, R10, 10 -- R10 = 100
        dut.Mem[24] = {6'b001011, 5'd10, 5'd10, 16'd10};
        dut.Mem[25] = 32'd0; // NOP
        dut.Mem[26] = 32'd0; // NOP
        dut.Mem[27] = 32'd0; // NOP

        // SW R4, 0(R7)  -- Mem[100] = 30
        dut.Mem[28] = {6'b001001, 5'd7,  5'd4,  16'd0};
        dut.Mem[29] = 32'd0; // NOP
        dut.Mem[30] = 32'd0; // NOP
        dut.Mem[31] = 32'd0; // NOP

        // LW R11, 0(R7)  -- R11 = 30
        dut.Mem[32] = {6'b100000, 5'd7,  5'd11, 16'd0};
        dut.Mem[33] = 32'd0; // NOP
        dut.Mem[34] = 32'd0; // NOP
        dut.Mem[35] = 32'd0; // NOP

        // HLT
        dut.Mem[36] = {6'b111111, 26'd0};
        dut.Mem[37] = 32'd0; // NOP
        dut.Mem[38] = 32'd0; // NOP
        dut.Mem[39] = 32'd0; // NOP

        // Wait for HALTED using clock-based polling instead of wait()
        repeat(2000) @(posedge clk1);

        // Results
        $display("===========================================");
        $display("           TEST RESULTS                    ");
        $display("===========================================");
        if (dut.Reg[4]  == 32'd30)  $display("[PASS] ADD:       R4  = %0d", dut.Reg[4]);
        else                         $display("[FAIL] ADD:       R4  = %0d (expected 30)", dut.Reg[4]);
        if (dut.Reg[5]  == 32'd10)  $display("[PASS] SUB:       R5  = %0d", dut.Reg[5]);
        else                         $display("[FAIL] SUB:       R5  = %0d (expected 10)", dut.Reg[5]);
        if (dut.Reg[6]  == 32'd50)  $display("[PASS] MUL:       R6  = %0d", dut.Reg[6]);
        else                         $display("[FAIL] MUL:       R6  = %0d (expected 50)", dut.Reg[6]);
        if (dut.Reg[8]  == 32'd15)  $display("[PASS] OR:        R8  = %0d", dut.Reg[8]);
        else                         $display("[FAIL] OR:        R8  = %0d (expected 15)", dut.Reg[8]);
        if (dut.Reg[9]  == 32'd1)   $display("[PASS] SLT:       R9  = %0d", dut.Reg[9]);
        else                         $display("[FAIL] SLT:       R9  = %0d (expected 1)", dut.Reg[9]);
        if (dut.Reg[10] == 32'd100) $display("[PASS] ADDI/SUBI: R10 = %0d", dut.Reg[10]);
        else                         $display("[FAIL] ADDI/SUBI: R10 = %0d (expected 100)", dut.Reg[10]);
        if (dut.Mem[100] == 32'd30) $display("[PASS] SW:        Mem[100] = %0d", dut.Mem[100]);
        else                         $display("[FAIL] SW:        Mem[100] = %0d (expected 30)", dut.Mem[100]);
        if (dut.Reg[11] == 32'd30)  $display("[PASS] LW:        R11 = %0d", dut.Reg[11]);
        else                         $display("[FAIL] LW:        R11 = %0d (expected 30)", dut.Reg[11]);
        $display("===========================================");
        $display("HALTED = %0b, PC = %0d", dut.HALTED, dut.PC);
        $finish;
    end

endmodule

