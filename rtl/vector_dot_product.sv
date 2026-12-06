module vector_dot_product #(
  parameter int DATA_WIDTH=16,
  parameter int VECTOR_LEN=8,
  parameter int ACC_WIDTH=2*DATA_WIDTH+$clog2(VECTOR_LEN)+1
)(
  input logic clk, input logic rst_n,
  input logic start,
  input logic signed [DATA_WIDTH-1:0] a [0:VECTOR_LEN-1],
  input logic signed [DATA_WIDTH-1:0] b [0:VECTOR_LEN-1],
  input logic saturate,
  output logic busy, output logic done,
  output logic signed [ACC_WIDTH-1:0] result,
  output logic overflow
);
  localparam int COUNT_WIDTH=(VECTOR_LEN <= 1) ? 1 : $clog2(VECTOR_LEN+1);
  logic [COUNT_WIDTH-1:0] index;
  logic signed [ACC_WIDTH-1:0] final_accum;
  logic signed [2*DATA_WIDTH-1:0] product;
  logic signed [ACC_WIDTH-1:0] product_ext;
  logic signed [ACC_WIDTH-1:0] accum, accum_next;
  logic signed [ACC_WIDTH-1:0] max_pos, min_neg;
  logic signed [ACC_WIDTH-1:0] saturated_value;
  logic term_overflow;

  assign product = a[index] * b[index];
  assign product_ext = {{(ACC_WIDTH-2*DATA_WIDTH){product[2*DATA_WIDTH-1]}},product};
  assign accum_next = accum + product_ext;
  assign final_accum = (term_overflow && saturate) ? saturated_value : accum_next;
  assign max_pos = {1'b0,{(ACC_WIDTH-1){1'b1}}};
  assign min_neg = {1'b1,{(ACC_WIDTH-1){1'b0}}};
  assign term_overflow = ((accum[ACC_WIDTH-1] == product_ext[ACC_WIDTH-1]) &&
                          (accum_next[ACC_WIDTH-1] != accum[ACC_WIDTH-1]));
  assign saturated_value = accum[ACC_WIDTH-1] ? min_neg : max_pos;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      index<='0; accum<='0; result<='0; busy<=0; done<=0; overflow<=0;
    end else begin
      done<=0;
      if(start && !busy) begin
        index<='0; accum<='0; overflow<=0; busy<=1;
      end else if(busy) begin
        accum<=accum_next;
        if(term_overflow) begin
          overflow<=1;
          if(saturate) accum<=saturated_value;
        end
        if(index == VECTOR_LEN-1) begin
          result <= final_accum;
          busy<=0; done<=1;
        end else index<=index+1'b1;
      end
    end
  end

`ifdef ENABLE_SVA
  property p_done_not_busy;
    @(posedge clk) disable iff(!rst_n) done |-> !busy;
  endproperty
  assert property(p_done_not_busy);
`endif
endmodule
