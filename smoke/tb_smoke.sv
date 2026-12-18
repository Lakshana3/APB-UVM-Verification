`timescale 1ns/1ps
module tb_smoke;
  reg clk=0, reset_n=0, sel=0, en=0, wr=0;
  reg [7:0] addr=0;
  reg [31:0] wd=0;
  reg [3:0] st=0;
  wire [31:0] rd;
  wire ready, err;
  integer checked=0, fd, rc, ew, ee, waits, i;
  reg [7:0] a;
  reg w;
  reg [31:0] d, expected;
  reg [3:0] s;
  always #5 clk=~clk;
  apb_regbank dut(.PCLK(clk),.PRESETn(reset_n),.PSEL(sel),.PENABLE(en),
    .PWRITE(wr),.PADDR(addr),.PWDATA(wd),.PSTRB(st),.PPROT(3'b000),
    .PRDATA(rd),.PREADY(ready),.PSLVERR(err));
  task transfer(input reg w,input reg[7:0] a,input reg[31:0] d,
      input reg[3:0] s,input integer ew,input integer ee,input reg[31:0] expected);
    begin
      @(negedge clk); sel=1; en=0; wr=w; addr=a; wd=d; st=s;
      @(negedge clk); en=1; waits=0;
      @(posedge clk);
      while(ready !== 1'b1) begin
        waits=waits+1;
        if(waits>16) $fatal(1,"timeout");
        @(posedge clk);
      end
      if(waits!=ew || err !== (ee!=0)) $fatal(1,"response addr=%h waits=%0d error=%b",a,waits,err);
      if(!w && !ee && rd !== expected) $fatal(1,"read addr=%h observed=%h expected=%h",a,rd,expected);
      checked=checked+1;
      // Caller starts next setup at the next negedge: back-to-back PSEL high.
    end
  endtask
  initial begin
    $dumpfile("results/smoke.vcd"); $dumpvars(0,tb_smoke);
    repeat(4) @(posedge clk);
    @(negedge clk); reset_n=1;
    fd=$fopen("tests/vectors.txt","r");
    if(!fd) $fatal(1,"Missing vectors: run python scripts/generate_vectors.py");
    while(!$feof(fd)) begin
      rc=$fscanf(fd,"%h %h %h %h %d %d %h\n",w,a,d,s,ew,ee,expected);
      if(rc==7) transfer(w,a,d,s,ew,ee,expected);
      else if(rc!=-1) $fatal(1,"Malformed vector row: fields=%0d",rc);
    end
    $fclose(fd);
    @(negedge clk); sel=0; en=0;
    if(checked!=1108) $fatal(1,"Wrong vector count: %0d",checked);
    $display("SMOKE PASS, %0d transactions",checked);
    $finish;
  end
  initial begin #400000; $fatal(1,"global timeout"); end
endmodule
