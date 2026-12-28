module decoder_tb;
  import chip_pkg::*;
  logic [31:0] instr, imm;
  logic [2:0] rd_addr, ra_addr, rb_addr;
  logic use_imm, write_enable, update_flags, halt;
  alu_op_t alu_op;
  decoder dut (.*);
  int errors = 0;

  // Build an instruction with rd=1, ra=2, rb=3 and the given number.
  task check(input string name, input logic [5:0] op, input logic [15:0] num,
             input logic [31:0] want_imm, input logic [3:0] want_alu,
             input logic want_we, want_flags, want_halt);
    instr = {op, 3'd1, 3'd2, 3'd3, 1'b1, num};
    #1;
    if (rd_addr !== 1 || ra_addr !== 2 || rb_addr !== 3 || use_imm !== 1) begin
      $display("FAIL %s: wrong register fields", name); errors++;
    end
    if (write_enable !== want_we) begin
      $display("FAIL %s: write_enable should be %b", name, want_we); errors++;
    end
    if (update_flags !== want_flags) begin
      $display("FAIL %s: update_flags should be %b", name, want_flags); errors++;
    end
    if (halt !== want_halt) begin
      $display("FAIL %s: halt should be %b", name, want_halt); errors++;
    end
    if (!want_halt && alu_op !== want_alu) begin
      $display("FAIL %s: alu_op should be %0d, got %0d", name, want_alu, alu_op); errors++;
    end
    if (!want_halt && imm !== want_imm) begin
      $display("FAIL %s: imm should be %h, got %h", name, want_imm, imm); errors++;
    end
  endtask

  initial begin
    //    name       opcode   number    imm           alu_op    we flags halt
    check("HALT",    OP_HALT, 16'h0005, 32'h00000005, ALU_ADD,  0, 0, 1);
    check("SET",     OP_SET,  16'hFFFF, 32'h0000FFFF, ALU_SET,  1, 0, 0);
    check("SETH",    OP_SETH, 16'h0005, 32'h00000005, ALU_SETH, 1, 0, 0);
    check("ADD",     OP_ADD,  16'h0005, 32'h00000005, ALU_ADD,  1, 1, 0);
    check("ADD -1",  OP_ADD,  16'hFFFF, 32'hFFFFFFFF, ALU_ADD,  1, 1, 0);
    check("SUB",     OP_SUB,  16'h0005, 32'h00000005, ALU_SUB,  1, 1, 0);
    check("AND",     OP_AND,  16'h0005, 32'h00000005, ALU_AND,  1, 1, 0);
    check("OR",      OP_OR,   16'h0005, 32'h00000005, ALU_OR,   1, 1, 0);
    check("XOR",     OP_XOR,  16'h0005, 32'h00000005, ALU_XOR,  1, 1, 0);
    check("CMP",     OP_CMP,  16'h0005, 32'h00000005, ALU_SUB,  0, 1, 0);
    check("SHL",     OP_SHL,  16'h0005, 32'h00000005, ALU_SHL,  1, 1, 0);
    check("SHR",     OP_SHR,  16'h0005, 32'h00000005, ALU_SHR,  1, 1, 0);
    check("RLC",     OP_RLC,  16'h0005, 32'h00000005, ALU_RLC,  1, 1, 0);
    check("RRC",     OP_RRC,  16'h0005, 32'h00000005, ALU_RRC,  1, 1, 0);
    check("unknown", 6'h3F,   16'h0005, 32'h00000005, ALU_ADD,  0, 0, 1);
    if (errors == 0) $display("PASS");
    else             $display("%0d problems", errors);
  end
endmodule