module program_memory_tb;
  logic clk = 0, write_enable = 0;
  logic [9:0] address = 0;
  logic [31:0] write_data = 0, read_data;
  int errors = 0;
  program_memory dut (.*);
  always #5 clk = ~clk;

  initial begin
    // Write a different value to a few addresses.
    for (int i = 0; i < 1024; i += 93) begin
      @(negedge clk);
      write_enable = 1; address = i; write_data = 32'hC0DE0000 + i;
    end
    @(negedge clk);
    write_enable = 0;

    // Read them back. The data arrives one clock after the address.
    for (int i = 0; i < 1024; i += 93) begin
      address = i;
      @(negedge clk);
      if (read_data !== 32'hC0DE0000 + i) begin
        $display("FAIL address %0d: expected %h, got %h", i, 32'hC0DE0000 + i, read_data);
        errors++;
      end
    end
    if (errors == 0) $display("PASS");
    $finish;
  end
endmodule