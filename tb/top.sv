`timescale 1ns/1ps
module top;
  import uvm_pkg::*;
  import apb_pkg::*;
  bit clk=0;
  bit reset_n=0;
  always #5 clk=~clk;
  apb_if bus(clk,reset_n);
  apb_regbank dut(.PCLK(clk),.PRESETn(reset_n),.PSEL(bus.PSEL),
    .PENABLE(bus.PENABLE),.PWRITE(bus.PWRITE),.PADDR(bus.PADDR),
    .PWDATA(bus.PWDATA),.PSTRB(bus.PSTRB),.PPROT(bus.PPROT),
    .PRDATA(bus.PRDATA),.PREADY(bus.PREADY),.PSLVERR(bus.PSLVERR));
  initial begin
    repeat(4) @(posedge clk);
    @(negedge clk); reset_n=1;
  end
  initial begin
    uvm_config_db#(virtual apb_if)::set(null,"*","vif",bus);
    run_test("apb_test");
  end
  initial begin
    #100000; $fatal(1,"Global simulation timeout");
  end
endmodule
