module decoder
   import chip_pkg::*;
(
   input logic [31:0] instr,

   output logic [2:0] rd_addr,
   output logic [2:0] ra_addr,
   output logic [2:0] rb_addr,
   output logic use_imm,
   output logic [31:0] imm,
   output alu_op_t alu_op,
   output logic write_enable,
   output logic update_flags,
   output logic halt
);

   assign rd_addr = instr[25:23];
   assign ra_addr = instr[22:20];
   assign rb_addr = instr[19:17];
   assign use_imm = instr[16];

   logic [5:0] opp;
   assign opp = instr[31:26];

   always_comb begin
      imm = {{16{instr[15]}}, instr[15:0]};
      alu_op = ALU_ADD;
      write_enable = 1;
      update_flags = 1;
      halt = 0;

      case (opp)
         OP_HALT: begin
            write_enable = 0;
            update_flags = 0;
            halt = 1;
         end 
         OP_SET: begin
            alu_op = ALU_SET;
            update_flags = 0;
            imm = {16'b0, instr[15:0]};
         end 
         OP_SETH: begin
            alu_op = ALU_SETH;
            update_flags = 0;
         end 
         OP_ADD: alu_op = ALU_ADD;
         OP_SUB: alu_op = ALU_SUB;
         OP_AND: alu_op = ALU_AND;
         OP_OR: alu_op = ALU_OR;
         OP_XOR: alu_op = ALU_XOR;
         OP_CMP: begin
            alu_op = ALU_SUB;
            write_enable = 0;
         end
         OP_SHL: alu_op = ALU_SHL;
         OP_SHR: alu_op = ALU_SHR;
         OP_RLC: alu_op = ALU_RLC;
         OP_RRC: alu_op = ALU_RRC; 

         default: begin
            write_enable = 0;
            update_flags = 0;
            halt = 1;
         end

      endcase
   end
endmodule