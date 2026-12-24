module programcounter (
   input logic clk,
   input logic rst_n,
   input logic thread,
   input logic stall,
   input logic jump,
   input logic [9:0] target,

   output logic [9:0] next_pc
);

   logic [9:0] pcs [2];

   always_comb begin
      if (stall) begin
         next_pc = pcs[thread];
      end
      else if (jump) begin
         next_pc = target;
      end
      else begin
         next_pc = pcs[thread] + 1;
      end
   end

   always_ff @(posedge clk) begin
      if (!rst_n) begin
         pcs[0] <= 0;
         pcs[1] <= 0;
      end
      else begin    
         pcs[thread] <= next_pc;
      end
   end
   
endmodule