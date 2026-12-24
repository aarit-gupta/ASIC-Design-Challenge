package chip_pkg;
   typedef enum logic [3:0] {  
      ALU_ADD, ALU_SUB, ALU_AND, ALU_OR, ALU_XOR,
      ALU_SHL, ALU_SHR, ALU_RLC, ALU_RRC,
      ALU_SET, ALU_SETH
   } alu_op_t;
endpackage