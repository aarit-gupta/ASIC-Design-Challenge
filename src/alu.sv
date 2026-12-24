module alu 
   import chip_pkg::*;
(
   input alu_op_t op,
   input logic [31:0] a,
   input logic [31:0] b,
   input logic carry_in,

   output logic [31:0] result,
   output logic carry_out,
   output logic zero
);

   assign zero = (result == 0);

   always_comb begin
      result = 0;
      carry_out = carry_in;

      case (op)
         ALU_ADD: {carry_out, result} = a + b;
         ALU_SUB: {carry_out, result} = a - b;
         ALU_AND: result = a & b;
         ALU_OR: result = a | b;
         ALU_XOR: result = a ^ b;
         ALU_SHL: {carry_out, result} = {1'b0, a} << b[4:0];
         ALU_SHR: {result, carry_out} = {a, 1'b0} >> b[4:0];
         ALU_RLC: begin
            carry_out = a[31];
            result = a << 1;
            result[0] = carry_in;
         end
         ALU_RRC: begin
            carry_out = a[0];
            result = a >> 1;
            result[31] = carry_in;
         end
         ALU_SET: result = b;
         ALU_SETH: result = {b[15:0], a[15:0]};

         default: ;
      endcase
   end

endmodule