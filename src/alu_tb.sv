module alu_tb;
  import chip_pkg::*;
  alu_op_t op;
  logic [31:0] a, b, result;
  logic carry_in, carry_out, zero;
  alu dut (.*);

  task check(input alu_op_t o, input logic [31:0] x, y, input logic ci,
             input logic [31:0] want, input logic want_c);
    op = o; a = x; b = y; carry_in = ci;
    #1;
    if (result !== want || carry_out !== want_c || zero !== (want == 0))
      $fatal(1, "%s a=%h b=%h carry_in=%b: expected %h carry %b zero %b, got %h carry %b zero %b",
             o.name(), x, y, ci, want, want_c, want == 0, result, carry_out, zero);
  endtask

  initial begin
    check(ALU_ADD,  1000,         521,          0, 1521,         0);
    check(ALU_ADD,  32'hFFFFFFFF, 1,            0, 0,            1);
    check(ALU_ADD,  1,            1,            1, 2,            0);
    check(ALU_SUB,  5,            3,            1, 2,            0);
    check(ALU_SUB,  3,            5,            0, 32'hFFFFFFFE, 1);
    check(ALU_SUB,  7,            7,            1, 0,            0);
    check(ALU_AND,  32'hF0F0,     32'hFF00,     1, 32'hF000,     1);
    check(ALU_OR,   32'hF0F0,     32'h0F00,     0, 32'hFFF0,     0);
    check(ALU_XOR,  32'hFFFF,     32'h00FF,     1, 32'hFF00,     1);
    check(ALU_SHL,  32'h80000001, 1,            0, 2,            1);
    check(ALU_SHL,  32'h00000001, 31,           1, 32'h80000000, 0);
    check(ALU_SHR,  32'h41,       1,            0, 32'h20,       1);
    check(ALU_SHR,  32'hAB000000, 24,           1, 32'hAB,       0);
    check(ALU_SHR,  1234,         0,            1, 1234,         0);
    check(ALU_RLC,  32'h80000000, 0,            1, 1,            1);
    check(ALU_RRC,  1,            0,            1, 32'h80000000, 1);
    check(ALU_RRC,  2,            0,            0, 1,            0);
    check(ALU_SET,  32'hFFFFFFFF, 60,           1, 60,           1);
    check(ALU_SETH, 32'hAAAA1234, 32'h0001,     0, 32'h00011234, 0);
    $display("PASS");
  end
endmodule