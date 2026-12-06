module vector_dot_product #(
  parameter int DATA_WIDTH = 16,
  parameter int VECTOR_LEN = 8,
  parameter int ACC_WIDTH = 2*DATA_WIDTH + $clog2(VECTOR_LEN) + 1
) (
  input  logic clk,
  input  logic rst_n,
  input  logic start,
  input  logic signed [DATA_WIDTH-1:0] a [0:VECTOR_LEN-1],
  input  logic signed [DATA_WIDTH-1:0] b [0:VECTOR_LEN-1],
  input  logic saturate,
  output logic busy,
  output logic done,
  output logic signed [ACC_WIDTH-1:0] result,
  output logic overflow
);
  localparam int INDEX_WIDTH = (VECTOR_LEN <= 2) ? 1 : $clog2(VECTOR_LEN);
  logic [INDEX_WIDTH-1:0] index;
  logic signed [2*DATA_WIDTH-1:0] product;
  logic signed [ACC_WIDTH-1:0] product_ext, accum, accum_sum;
  logic signed [ACC_WIDTH-1:0] max_positive, min_negative, saturated_sum, selected_sum;
  logic overflow_now;

  // Assignment to the wider signed destination sign-extends the complete product.
  assign product = $signed(a[index]) * $signed(b[index]);
  assign product_ext = product;
  assign accum_sum = accum + product_ext;

  // Two's-complement signed-add overflow: operands have equal signs, result sign changes.
  assign overflow_now =
      (accum[ACC_WIDTH-1] == product_ext[ACC_WIDTH-1]) &&
      (accum_sum[ACC_WIDTH-1] != accum[ACC_WIDTH-1]);

  assign max_positive = {1'b0, {(ACC_WIDTH-1){1'b1}}};
  assign min_negative = {1'b1, {(ACC_WIDTH-1){1'b0}}};
  assign saturated_sum = accum[ACC_WIDTH-1] ? min_negative : max_positive;
  assign selected_sum = (overflow_now && saturate) ? saturated_sum : accum_sum;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      index <= '0;
      accum <= '0;
      result <= '0;
      busy <= 1'b0;
      done <= 1'b0;
      overflow <= 1'b0;
    end else begin
      done <= 1'b0;
      // start is accepted only in the idle state; a pulse while busy is ignored.
      if (start && !busy) begin
        index <= '0;
        accum <= '0;
        overflow <= 1'b0;
        busy <= 1'b1;
      end else if (busy) begin
        accum <= selected_sum;
        if (overflow_now) overflow <= 1'b1;
        if (index == VECTOR_LEN-1) begin
          result <= selected_sum;
          busy <= 1'b0;
          done <= 1'b1;
          index <= '0;
        end else begin
          index <= index + 1'b1;
        end
      end
    end
  end

  initial begin
    if (DATA_WIDTH < 1) $fatal(1, "DATA_WIDTH must be positive");
    if (VECTOR_LEN < 1) $fatal(1, "VECTOR_LEN must be positive");
    if (ACC_WIDTH < 2*DATA_WIDTH)
      $fatal(1, "ACC_WIDTH must be at least 2*DATA_WIDTH");
  end
endmodule
