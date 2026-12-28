module core_tb;
  import chip_pkg::*;
  logic clk = 0, rst_n = 0;
  logic [9:0] pmem_addr;
  logic [31:0] pmem_data;
  int errors = 0;

  core dut (.*);
  always #5 clk = ~clk;

  // Fake program memory, one clock slow like the real SRAM.
  // Each thread gets its own program, so mix-ups between them show.
  logic [31:0] mem [2][16];
   always_ff @(posedge clk)
    pmem_data <= rst_n ? mem[dut.thread][pmem_addr[3:0]] : inum(OP_SET, 7, 0, 99);

  // Instruction with a number:    op rd, ra, num
  function logic [31:0] inum(input logic [5:0] op, input logic [2:0] rd, ra, input logic [15:0] num);
    return {op, rd, ra, 3'd0, 1'b1, num};
  endfunction
  // Instruction with registers:   op rd, ra, rb
  function logic [31:0] ireg(input logic [5:0] op, input logic [2:0] rd, ra, rb);
    return {op, rd, ra, rb, 1'b0, 16'd0};
  endfunction

  task load(input int t, input logic [15:0] x, y, bits);
    mem[t][0] = inum(OP_SET, 0, 0, 7);       // r0 = 7
    mem[t][1] = inum(OP_SET, 1, 0, x);       // r1 = x
    mem[t][2] = inum(OP_SET, 2, 0, y);       // r2 = y
    mem[t][3] = ireg(OP_ADD, 3, 1, 2);       // r3 = r1 + r2
    mem[t][4] = inum(OP_SET, 4, 0, bits);    // r4 = bits
    mem[t][5] = inum(OP_SHR, 4, 4, 1);       // lowest bit goes to carry
    mem[t][6] = inum(OP_SET, 5, 0, 0);       // r5 = 0, carry must survive
    mem[t][7] = ireg(OP_RRC, 5, 5, 0);       // carry goes to the top of r5
    mem[t][8] = 32'd0;                       // halt
    for (int i = 9; i < 16; i++)
      mem[t][i] = inum(OP_SET, 0, 0, 99);    // must never run
  endtask

  task check(input int t, r, input logic [31:0] want, input string what);
    if (dut.reg_i.regs[t][r] !== want) begin
      $display("FAIL thread %0d r%0d (%s): expected %h, got %h",
               t, r, what, want, dut.reg_i.regs[t][r]);
      errors++;
    end
  endtask

  initial begin
    load(0, 12,  5,  1);
    load(1, 100, 23, 2);
    repeat (4) @(negedge clk);
    rst_n = 1;
    repeat (60) @(negedge clk);

    check(0, 1, 12,           "set");
    check(0, 2, 5,            "set");
    check(0, 3, 17,           "add");
    check(0, 5, 32'h80000000, "carry flag into rrc");
    check(0, 0, 7,            "first instruction runs, halt stops");
    check(1, 1, 100,          "set");
    check(1, 2, 23,           "set");
    check(1, 3, 123,          "add");
    check(1, 5, 0,            "carry flag into rrc");
    check(1, 0, 7,            "first instruction runs, halt stops");

    for (int t = 0; t < 2; t++) begin
      if (pmem_addr !== 8) begin
        $display("FAIL thread %0d: PC should stay at 8, got %0d", dut.thread, pmem_addr); errors++;
      end
      if (dut.reg_i.regs[t][7] === 99) begin
        $display("FAIL thread %0d: junk ran before the thread started", t); errors++;
      end
      @(negedge clk);
    end

    if (errors == 0) $display("PASS");
    else             $display("%0d problems", errors);
    $finish;
  end
endmodule