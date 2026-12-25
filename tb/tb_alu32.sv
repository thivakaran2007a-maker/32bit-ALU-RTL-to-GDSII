`timescale 1ns/1ps
module tb_alu32;
  reg clk=0, rst=1;
  reg [31:0] a=0,b=0, pending=0;
  reg [2:0] opcode=0;
  wire [31:0] result;
  integer i, checks=0, seed=1234567, trace;
  reg [31:0] x,y;
  alu32 dut(.*);
  always #5 clk=~clk;

  function automatic [31:0] model(input [31:0] u,v, input [2:0] op);
    case(op)
      0: model=u+v;
      1: model=u-v;
      2: model=u&v;
      3: model=u|v;
      4: model=u^v;
      5: model=~u;
      6: model=u<<(v%32);
      7: model=u>>(v%32);
    endcase
  endfunction

  task automatic apply(input [2:0] op,input [31:0] u,v,input reset);
    begin
      @(negedge clk);
      opcode=op; a=u; b=v; rst=reset;
      @(posedge clk); #1;
      if (result !== (reset ? 32'b0 : pending))
        $fatal(1,"cycle %0d expected %h got %h", checks, reset ? 0 : pending, result);
      if(checks<12) $fdisplay(trace,"%0d %0d %0d %0d %0d %0d",checks,rst,opcode,a,b,result);
      pending=reset ? 0 : model(u,v,op);
      checks=checks+1;
    end
  endtask

  initial begin
    trace=$fopen("build/trace.txt","w");
    $dumpfile("build/alu32.vcd"); $dumpvars(0,tb_alu32);
    apply(0,10,5,0); apply(1,20,8,0);
    apply(2,12,10,0); apply(3,12,10,0);
    apply(4,12,10,0); apply(5,5,0,0);
    apply(6,5,2,0); apply(7,20,2,0);
    apply(0,'1,1,0); apply(1,0,1,0);
    apply(6,1,31,0); apply(7,32'h80000000,31,0);
    apply(7,32'h80000000,32,0);
    apply(0,1,2,0); apply(0,0,0,1);
    for(i=0;i<10000;i=i+1) begin
      x=$random(seed); y=$random(seed);
      apply(i%8,x,y,0);
    end
    apply(0,0,0,0);
    $fclose(trace);
    $display("PASS %0d cycle checks, including 10000 randomized operand pairs",checks);
    $finish;
  end
endmodule
