`timescale 1ns/1ps
package apb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  class apb_item extends uvm_sequence_item;
    rand bit [7:0] addr;
    rand bit wr;
    rand bit [31:0] data;
    rand bit [3:0] strb;
    logic [31:0] rdata;
    logic error;
    int unsigned waits;
    constraint c_addr { addr dist {[0:31]:=8,[32:255]:=1}; }
    constraint c_strb { if (!wr) strb == 0; }
    `uvm_object_utils(apb_item)
    function new(string name="apb_item"); super.new(name); endfunction
  endclass

  class apb_sequence extends uvm_sequence #(apb_item);
    `uvm_object_utils(apb_sequence)
    function new(string name="apb_sequence"); super.new(name); endfunction
    task send(bit wr, bit[7:0] addr, bit[31:0] data=0, bit[3:0] strb=0);
      apb_item req=apb_item::type_id::create("directed");
      start_item(req);
      req.wr=wr; req.addr=addr; req.data=data; req.strb=wr?strb:0;
      finish_item(req);
    endtask
    task body();
      apb_item req;
      // Initial reset values, all locations, all stall lengths.
      for(int i=0;i<8;i++) send(0,8'(4*i));
      for(int i=0;i<8;i++) begin
        send(1,8'(4*i),32'h12340000+i,4'hf);
        send(0,8'(4*i));
      end
      // Every byte-enable mask, including no-op; read-after-write.
      for(int m=0;m<16;m++) begin
        send(1,8'h0c,32'hA5B6C7D8 ^ m,4'(m));
        send(0,8'h0c);
      end
      send(1,8'h01,32'hdeadbeef,4'hf);
      send(0,8'h00);
      send(0,8'h20);
      send(1,8'hff,32'hffffffff,4'hf);
      for(int i=0;i<250;i++) begin
        req=apb_item::type_id::create("random_item");
        start_item(req);
        if(!req.randomize()) `uvm_fatal("RAND","Randomization failed")
        finish_item(req);
      end
      for(int i=0;i<8;i++) send(0,8'(4*i));
    endtask
  endclass

  class apb_driver extends uvm_driver #(apb_item);
    `uvm_component_utils(apb_driver)
    virtual apb_if vif;
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db#(virtual apb_if)::get(this,"","vif",vif))
        `uvm_fatal("NOVIF","Bus not configured")
    endfunction
    task idle();
      vif.PSEL=0; vif.PENABLE=0; vif.PWRITE=0; vif.PADDR=0;
      vif.PWDATA=0; vif.PSTRB=0; vif.PPROT=0;
    endtask
    task run_phase(uvm_phase phase);
      apb_item req;
      int cycles;
      idle();
      wait(vif.PRESETn === 1'b1);
      forever begin
        @(negedge vif.PCLK);
        idle();
        // A ready item permits a new SETUP without an intervening idle cycle.
        req=null;
        seq_item_port.try_next_item(req);
        if(req==null) continue;
        vif.PSEL=1; vif.PENABLE=0; vif.PWRITE=req.wr;
        vif.PADDR=req.addr; vif.PWDATA=req.data; vif.PSTRB=req.strb;
        @(negedge vif.PCLK); vif.PENABLE=1;
        cycles=0;
        do begin
          @(posedge vif.PCLK);
          cycles++;
          if(cycles>16) `uvm_fatal("TIMEOUT","APB transfer did not complete")
        end while(vif.PREADY !== 1'b1);
        // Completion observed at the rising edge; the next falling edge
        // starts another setup or idle. Leave signals stable until then.
        req.rdata=vif.PRDATA; req.error=vif.PSLVERR; req.waits=cycles-1;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)
    virtual apb_if vif;
    uvm_analysis_port #(apb_item) ap;
    function new(string name,uvm_component parent);
      super.new(name,parent); ap=new("ap",this);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db#(virtual apb_if)::get(this,"","vif",vif))
        `uvm_fatal("NOVIF","Bus not configured")
    endfunction
    task run_phase(uvm_phase phase);
      apb_item t;
      int stalls=0;
      forever begin
        @(posedge vif.PCLK);
        if(!vif.PRESETn || (vif.PSEL && !vif.PENABLE)) stalls=0;
        else if(vif.PSEL && vif.PENABLE) begin
          if(vif.PREADY === 1'b1) begin
            t=apb_item::type_id::create("observed");
            t.addr=vif.PADDR; t.wr=vif.PWRITE; t.data=vif.PWDATA;
            t.strb=vif.PSTRB; t.rdata=vif.PRDATA; t.error=vif.PSLVERR;
            t.waits=stalls; ap.write(t); stalls=0;
          end else stalls++;
        end
      end
    endtask
  endclass

  class apb_agent extends uvm_agent;
    `uvm_component_utils(apb_agent)
    uvm_sequencer#(apb_item) seqr;
    apb_driver drv;
    apb_monitor mon;
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      mon=apb_monitor::type_id::create("mon",this);
      if(get_is_active()==UVM_ACTIVE) begin
        seqr=uvm_sequencer#(apb_item)::type_id::create("seqr",this);
        drv=apb_driver::type_id::create("drv",this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if(get_is_active()==UVM_ACTIVE) drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction
  endclass

  class apb_scoreboard extends uvm_subscriber #(apb_item);
    `uvm_component_utils(apb_scoreboard)
    bit [31:0] refmem[8];
    int unsigned checked;
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void write(apb_item t);
      bit valid_addr;
      int idx, expected_waits;
      valid_addr=(t.addr<32 && (t.addr%4)==0);
      idx=int'(t.addr)/4;
      expected_waits=valid_addr ? (idx % 4) : 0;
      checked++;
      if(t.error !== !valid_addr)
        `uvm_error("ERROR_RESP",$sformatf("addr=%h observed=%b expected=%b",t.addr,t.error,!valid_addr))
      if(t.waits!=expected_waits)
        `uvm_error("WAIT",$sformatf("addr=%h waits=%0d expected=%0d",t.addr,t.waits,expected_waits))
      if(valid_addr) begin
        if(t.wr) begin
          // Independently build a bit mask rather than copying RTL's lane assignments.
          bit[31:0] mask;
          mask=0;
          for(int b=0;b<32;b++) mask[b]=t.strb[b/8];
          refmem[idx]=(refmem[idx]&~mask)|(t.data&mask);
        end else if(t.rdata !== refmem[idx])
          `uvm_error("MISMATCH",$sformatf("addr=%h actual=%h expected=%h",t.addr,t.rdata,refmem[idx]))
      end
      // Read data on an error is not compared (APB does not require a value).
    endfunction
    function void check_phase(uvm_phase phase);
      if(checked!=318)
        `uvm_error("COUNT",$sformatf("Expected 318 completions, observed %0d",checked))
    endfunction
    function void report_phase(uvm_phase phase);
      `uvm_info("SCOREBOARD",$sformatf("Observed %0d completed transactions",checked),UVM_LOW)
    endfunction
  endclass

  class apb_coverage extends uvm_subscriber #(apb_item);
    `uvm_component_utils(apb_coverage)
    covergroup cg with function sample(bit wr, bit valid_addr, bit[3:0] strb,
                                       int unsigned waits, bit error);
      cp_direction: coverpoint wr;
      cp_valid: coverpoint valid_addr;
      cp_error: coverpoint error;
      cp_wait: coverpoint waits { bins lengths[]={0,1,2,3}; illegal_bins others=default; }
      cp_strb: coverpoint strb iff(wr && valid_addr) { bins masks[]={[0:15]}; }
      cx_direction_valid: cross cp_direction,cp_valid;
    endgroup
    function new(string name,uvm_component parent); super.new(name,parent); cg=new(); endfunction
    function void write(apb_item t);
      cg.sample(t.wr,(t.addr<32 && t.addr%4==0),t.strb,t.waits,t.error);
    endfunction
    function void report_phase(uvm_phase phase);
      `uvm_info("COVERAGE",$sformatf("Functional coverage=%0.2f%%",cg.get_inst_coverage()),UVM_LOW)
    endfunction
  endclass

  class apb_env extends uvm_env;
    `uvm_component_utils(apb_env)
    apb_agent agent;
    apb_scoreboard sb;
    apb_coverage cov;
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agent=apb_agent::type_id::create("agent",this);
      sb=apb_scoreboard::type_id::create("sb",this);
      cov=apb_coverage::type_id::create("cov",this);
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agent.mon.ap.connect(sb.analysis_export);
      agent.mon.ap.connect(cov.analysis_export);
    endfunction
  endclass

  class apb_test extends uvm_test;
    `uvm_component_utils(apb_test)
    apb_env env;
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env=apb_env::type_id::create("env",this);
    endfunction
    task run_phase(uvm_phase phase);
      apb_sequence seq=apb_sequence::type_id::create("seq");
      phase.raise_objection(this);
      seq.start(env.agent.seqr);
      // Ensure final bus completion is scored before run phase ends.
      repeat(2) @(posedge env.agent.drv.vif.PCLK);
      phase.drop_objection(this);
    endtask
  endclass
endpackage
