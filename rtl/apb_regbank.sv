`timescale 1ns/1ps
// Educational APB4 peripheral: 8 words, byte lanes, deterministic stalls.
// Invalid writes do not change state. PPROT is accepted but not interpreted.
module apb_regbank (
  input logic PCLK, PRESETn, PSEL, PENABLE, PWRITE,
  input logic [7:0] PADDR,
  input logic [31:0] PWDATA,
  input logic [3:0] PSTRB,
  input logic [2:0] PPROT,
  output logic [31:0] PRDATA,
  output logic PREADY, PSLVERR
);
  logic [31:0] regs [0:7];
  logic [1:0] remaining;
  logic valid_addr;
  assign valid_addr = (PADDR[1:0] == 2'b00 && PADDR < 8'h20);
  // Address 0x00 has zero waits, 0x04 one, 0x08 two, 0x0c three;
  // the pattern repeats at 0x10. Invalid requests complete without stalls.
  always_comb begin
    PREADY = PSEL && PENABLE && (remaining == 0);
    PSLVERR = PREADY && !valid_addr;
    PRDATA = 32'b0;
    if (PSEL && !PWRITE && valid_addr)
      PRDATA = regs[PADDR[4:2]];
  end
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      remaining <= 0;
      for (int i=0; i<8; i++) regs[i] <= 0;
    end else if (PSEL && !PENABLE) begin
      remaining <= valid_addr ? PADDR[3:2] : 2'b00;
    end else if (PSEL && PENABLE) begin
      if (remaining != 0) remaining <= remaining - 2'd1;
      else if (valid_addr && PWRITE)
        for (int j=0; j<4; j++)
          if (PSTRB[j]) regs[PADDR[4:2]][8*j +: 8] <= PWDATA[8*j +: 8];
    end
  end
endmodule
