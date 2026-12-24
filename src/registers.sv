module registers (
   input logic clk,
   input logic thread,
   input logic [2:0] ra_addr,
   input logic [2:0] rb_addr,
   input logic write_enable,
   input logic [2:0] rd_addr,
   input logic [31:0] rd_data,

   output logic [31:0] ra_data,
   output logic [31:0] rb_data
);

   logic [31:0] regs [2][8];

   assign ra_data = regs[thread][ra_addr];
   assign rb_data = regs[thread][rb_addr];

   always_ff @(posedge clk) begin
      if (write_enable) begin
         regs[thread][rd_addr] <= rd_data;
      end
   end
   
endmodule