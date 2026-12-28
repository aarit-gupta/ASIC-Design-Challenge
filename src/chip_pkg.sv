package chip_pkg;
   typedef enum logic [3:0] {  
      ALU_ADD, ALU_SUB, ALU_AND, ALU_OR, ALU_XOR,
      ALU_SHL, ALU_SHR, ALU_RLC, ALU_RRC,
      ALU_SET, ALU_SETH
   } alu_op_t;

   typedef enum logic [5:0] {
      OP_HALT, OP_JMP, OP_DJNZ, OP_CALL, OP_RET,
      OP_SET, OP_SETH,
      OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR,
      OP_CMP,
      OP_SHL, OP_SHR, OP_RLC, OP_RRC
   } opcode_t;
endpackage