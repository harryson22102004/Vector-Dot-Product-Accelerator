module tb_vector_dot_product;
  timeunit 1ns;
  timeprecision 1ps;
  localparam int W = 8;
  localparam int N = 8;
  localparam int AW = 16;

  logic clk = 1'b0, rst_n = 1'b0, start = 1'b0, saturate = 1'b0;
  logic busy, done, overflow;
  logic signed [W-1:0] a [0:N-1], b [0:N-1];
  logic signed [AW-1:0] result;
  int errors = 0, completed = 0;
  always #5 clk = ~clk;

  vector_dot_product #(.DATA_WIDTH(W), .VECTOR_LEN(N), .ACC_WIDTH(AW)) dut (.*);

  function automatic longint signed wrap_signed(input longint signed value);
    logic [AW-1:0] bits;
    bits = value[AW-1:0];
    return $signed(bits);
  endfunction

  task automatic prepare_pattern(input int pattern);
    for (int i = 0; i < N; i++) begin
      case (pattern)
        0: begin a[i] = i*5-17; b[i] = i*3-9; end
        1: begin a[i] = -8'sd128; b[i] = -8'sd128; end
        2: begin a[i] = -8'sd128; b[i] = 8'sd127; end
        3: begin
          if ((i % 2) == 0) begin a[i] = 8'sd91; b[i] = 8'sd73; end
          else begin a[i] = -8'sd91; b[i] = 8'sd73; end
        end
        default: begin
          a[i] = $urandom_range(0,255);
          b[i] = $urandom_range(0,255);
        end
      endcase
    end
  endtask

  task automatic run_case(input int pattern, input bit sat);
    longint signed model_acc, next_value, max_value, min_value;
    bit model_overflow;
    max_value = (64'sd1 <<< (AW-1)) - 1;
    min_value = -(64'sd1 <<< (AW-1));
    model_acc = 0;
    model_overflow = 0;
    prepare_pattern(pattern);

    for (int i = 0; i < N; i++) begin
      next_value = model_acc +
          (longint'($signed(a[i])) * longint'($signed(b[i])));
      if ((next_value > max_value) || (next_value < min_value)) begin
        model_overflow = 1;
        if (sat) begin
          if (next_value > max_value) model_acc = max_value;
          else model_acc = min_value;
        end else model_acc = wrap_signed(next_value);
      end else model_acc = next_value;
    end

    @(negedge clk);
    saturate = sat;
    start = 1'b1;
    @(negedge clk);
    start = 1'b0;

    // A second start pulse while busy must not restart the current operation.
    @(negedge clk);
    if (busy) start = 1'b1;
    @(negedge clk);
    start = 1'b0;

    wait (done === 1'b1);
    #1;
    completed++;
    if (result !== $signed(model_acc[AW-1:0])) begin
      $error("pattern=%0d sat=%0b result=%0d expected=%0d",
             pattern, sat, result, model_acc);
      errors++;
    end
    if (overflow !== model_overflow) begin
      $error("pattern=%0d sat=%0b overflow=%0b expected=%0b",
             pattern, sat, overflow, model_overflow);
      errors++;
    end
    if (busy !== 1'b0) begin
      $error("busy remained high after done");
      errors++;
    end
    @(negedge clk);
  endtask

  initial begin
    for (int i = 0; i < N; i++) begin a[i] = '0; b[i] = '0; end
    repeat (3) @(posedge clk);
    rst_n = 1'b1;
    repeat (2) @(posedge clk);

    run_case(0, 0);
    run_case(1, 0);
    run_case(1, 1);
    run_case(2, 0);
    run_case(2, 1);
    run_case(3, 0);
    for (int k = 0; k < 25; k++) run_case(4, (k % 2));

    // Reset during active computation aborts the operation and clears status.
    @(negedge clk);
    prepare_pattern(1);
    start = 1'b1;
    @(negedge clk);
    start = 1'b0;
    repeat (2) @(posedge clk);
    @(negedge clk);
    rst_n = 1'b0;
    repeat (2) @(posedge clk);
    #1;
    if (busy || done || overflow || result !== '0) begin
      $error("asynchronous reset did not clear DUT state");
      errors++;
    end
    rst_n = 1'b1;
    repeat (2) @(posedge clk);

    $display("DOT_PRODUCT_RESULT completed=%0d errors=%0d", completed, errors);
    if (errors != 0) $fatal(1, "dot-product regression failed");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "testbench watchdog expired");
  end
endmodule
