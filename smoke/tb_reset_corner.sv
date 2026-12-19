`timescale 1ns/1ps
module tb_reset_corner;
 reg PCLK=0,PRESETn=1,PSEL=0,PENABLE=0,PWRITE=0;
 reg [7:0] PADDR=0; reg [31:0] PWDATA=0;
 reg [3:0] PSTRB=0;reg [2:0] PPROT=0;
 wire [31:0] PRDATA;wire PREADY,PSLVERR;
 apb_regbank dut(.*);
 always #5 PCLK=~PCLK;
 integer checks=0;
 task transfer(input bit wr,input [7:0] addr,input [31:0] data,input [3:0] strb,input [31:0] exp);
    integer waits;
    begin
       @(negedge PCLK);PSEL=1;PENABLE=0;PWRITE=wr;PADDR=addr;PWDATA=data;PSTRB=strb;
       @(negedge PCLK);PENABLE=1;waits=0;
       @(posedge PCLK);
       while(PREADY!==1) begin waits++;if(waits>8)$fatal(1,"timeout");@(posedge PCLK);end
       if(PSLVERR!==0||waits!=addr[3:2])$fatal(1,"response after reset");
       if(!wr&&PRDATA!==exp)$fatal(1,"read mismatch addr=%h expected=%h actual=%h",addr,exp,PRDATA);
       checks++;
       @(negedge PCLK);PSEL=0;PENABLE=0;
    end
 endtask
 integer i;
 initial begin
   #2;PRESETn=0;repeat(2) @(negedge PCLK);PRESETn=1;
   transfer(1,8'h0c,32'hdeadbeef,4'hf,0);
   transfer(0,8'h0c,0,0,32'hdeadbeef);
   // Interrupt a three-wait-state access before completion.
   @(negedge PCLK);PSEL=1;PENABLE=0;PWRITE=1;PADDR=8'h0c;PWDATA=32'h11223344;PSTRB=4'hf;
   @(negedge PCLK);PENABLE=1;
   @(posedge PCLK);if(PREADY!==0)$fatal(1,"expected wait state");
   #2;PRESETn=0;PSEL=0;PENABLE=0;
   repeat(2) @(negedge PCLK);PRESETn=1;
   for(i=0;i<8;i++) transfer(0,i*4,0,0,0);
   transfer(1,8'h0c,32'h0000abcd,4'h3,0);
   transfer(0,8'h0c,0,0,32'h0000abcd);
   if(checks!=12)$fatal(1,"wrong check count");
   $display("APB RESET CORNER PASS: %0d completed transfers; reset interrupted stalled write",checks);$finish;
 end
 initial begin #10000;$fatal(1,"timeout");end
endmodule
