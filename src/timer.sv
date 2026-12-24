module timer (
   input logic clk,
   input logic rst_n,
   output logic [31:0] now,
   
   output logic thread
);
   
   assign thread = now[0];

   always_ff @(posedge clk) begin
      if (!rst_n) begin
         now <= 0;
      end
      else begin
         now <= now + 1; 
      end
   end
endmodule