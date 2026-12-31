`timescale 1ns/1ps
interface apb_if(input logic PCLK, PRESETn);
  logic PSEL, PENABLE, PWRITE, PREADY, PSLVERR;
  logic [7:0] PADDR;
  logic [31:0] PWDATA, PRDATA;
  logic [3:0] PSTRB;
  logic [2:0] PPROT;
  logic reset_req=0; // Testbench-only request; top owns PRESETn.
  // The driver drives on falling edges; the DUT and monitor sample on rising edges.
  // Single-peripheral assumptions: PENABLE is low when PSEL is low.
  a_enable: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PENABLE |-> PSEL) else $error("PENABLE without PSEL");
  a_setup: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSEL && !PENABLE |=> PSEL && PENABLE &&
      $stable({PADDR,PWRITE,PWDATA,PSTRB,PPROT}))
    else $error("Setup must be followed by stable access");
  a_wait: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSEL && PENABLE && !PREADY |=> PSEL && PENABLE &&
      $stable({PADDR,PWRITE,PWDATA,PSTRB,PPROT}))
    else $error("Controls changed during stall");
  a_finish: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSEL && PENABLE && PREADY |=> !PENABLE)
    else $error("Transfer must leave access phase after completion");
  a_read_strobe: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSEL && !PWRITE |-> (PSTRB == 0)) else $error("Read strobe nonzero");
  a_error_phase: assert property (@(posedge PCLK) disable iff (!PRESETn)
    PSLVERR |-> PSEL && PENABLE && PREADY) else $error("Error outside completion (DUT contract)");
endinterface
