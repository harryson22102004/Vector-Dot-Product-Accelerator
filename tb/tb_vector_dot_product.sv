`timescale 1ns/1ps
module tb_vector_dot_product;
  localparam int W=16,N=8,AW=2*W+$clog2(N)+1;
  logic clk=0,rst_n=0,start,saturate,busy,done,overflow;
  logic signed [W-1:0] a[0:N-1],b[0:N-1];
  logic signed [AW-1:0] result;
  longint signed expected;
  int errors=0;
  always #5 clk=~clk;
  vector_dot_product #(.DATA_WIDTH(W),.VECTOR_LEN(N),.ACC_WIDTH(AW)) dut(.*);
  task automatic run_case(input int seed);
    expected=0;
    for(int i=0;i<N;i++) begin
      a[i]=W'($signed((seed*17+i*31)%511)-255);
      b[i]=W'($signed((seed*23+i*19)%401)-200);
      expected += $signed(a[i])*$signed(b[i]);
    end
    @(negedge clk); start=1; @(negedge clk); start=0;
    wait(done); #1;
    if(result !== expected[AW-1:0]) begin
      $error("seed=%0d result=%0d expected=%0d",seed,result,expected); errors++;
    end
  endtask
  initial begin
    start=0; saturate=0;
    for(int i=0;i<N;i++) begin a[i]=0;b[i]=0;end
    repeat(3) @(posedge clk); rst_n=1;
    run_case(1); run_case(7); run_case(23); run_case(91);
    $display("dot-product summary: errors=%0d",errors);
    if(errors) $fatal(1,"accelerator test failed");
    $finish;
  end
endmodule
