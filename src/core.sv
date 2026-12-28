module core
   import chip_pkg::*;
(
   input logic clk,
   input logic rst_n,
   output logic [9:0] pmem_addr,
   input logic [31:0] pmem_data
);

   logic thread;
   logic [31:0] instr;

   timer timer_i (
      .clk(clk),
      .rst_n(rst_n),
      .now(),
      .thread(thread)
   );

   logic halt;
   logic active;
   logic stall;

   programcounter pc_i (
      .clk(clk),
      .rst_n(rst_n),
      .thread(thread),
      .stall(stall),
      .jump(1'b0),
      .target(10'd0),
      .next_pc(pmem_addr)
   );

   logic [2:0] rd_addr;
   logic [2:0] ra_addr;
   logic [2:0] rb_addr;

   logic write_enable;
   alu_op_t alu_op;

   logic use_imm;
   logic [31:0] imm;

   logic update_flags;

   decoder dec_i (
      .instr(instr),
      .rd_addr(rd_addr),
      .ra_addr(ra_addr),
      .rb_addr(rb_addr),
      .use_imm(use_imm),
      .imm(imm),
      .alu_op(alu_op),
      .write_enable(write_enable),
      .update_flags(update_flags),
      .halt(halt)
   );

   logic [31:0] ra_data;
   logic [31:0] rb_data;

   logic [31:0] a;
   logic [31:0] b;
   logic [31:0] result;

   logic carry_out;
   logic zero_out;

   logic [1:0] carry_flag;
   logic [1:0] zero_flag;
   logic [1:0] halted;
   logic [1:0] started;
   
   assign a = ra_data;
   assign b = use_imm ? imm : rb_data;

   assign active = started[thread] && !halted[thread];
   assign stall = !active || halt;

   alu alu_i (
      .op(alu_op),
      .a(a),
      .b(b),
      .carry_in(carry_flag[thread]),
      .result(result),
      .carry_out(carry_out),
      .zero(zero_out)
   );

   registers reg_i (
      .clk(clk),
      .thread(thread),
      .ra_addr(ra_addr),
      .rb_addr(rb_addr),
      .write_enable(write_enable && active),
      .rd_addr(rd_addr),
      .rd_data(result),
      .ra_data(ra_data),
      .rb_data(rb_data)
   );

   always_ff @(posedge clk) begin
      instr <= pmem_data;
      if (!rst_n) begin
         carry_flag <= 0;
         zero_flag <= 0;
         halted <= 0;
         started <= 0;
      end
      else begin 
         started[thread] <= 1;

         if (active && halt) begin
            halted[thread] <= 1;
         end

         if (active && update_flags) begin
            carry_flag[thread] <= carry_out;
            zero_flag[thread] <= zero_out;
         end
      end
   end

endmodule