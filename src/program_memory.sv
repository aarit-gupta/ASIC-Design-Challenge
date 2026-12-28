module program_memory (
   input logic clk,
   input logic [9:0] address,
   input logic write_enable,
   input logic [31:0] write_data,
   output logic [31:0] read_data
);

   RM_IHPSG13_1P_1024x32_c2_bm_bist sram_i (
      .A_CLK(clk),
      .A_ADDR(address),
      .A_DIN(write_data),
      .A_DOUT(read_data),
      .A_WEN(write_enable),
      .A_REN(!write_enable),
      .A_MEN(1'b1),
      .A_DLY(1'b1),
      .A_BM(32'hFFFFFFFF),

      .A_BIST_CLK(1'b0),
      .A_BIST_EN(1'b0),
      .A_BIST_MEN(1'b0),
      .A_BIST_WEN(1'b0),
      .A_BIST_REN(1'b0),
      .A_BIST_ADDR(10'd0),
      .A_BIST_DIN(32'd0),
      .A_BIST_BM(32'd0)
   );
endmodule