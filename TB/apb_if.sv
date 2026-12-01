//APB interfcae named apb_if
              // APB PWDATA and PRDATA Bus width
`ifndef apb_interface
`define apb_interface
`include "uvm_macros.svh"
`include "tb_defines.sv"
interface apb_if(input bit PCLK);
	
  //signals
	logic [`ADDR_WIDTH-1:0] PADDR;
	logic [`DATA_WIDTH-1:0] PWDATA;
	logic [`DATA_WIDTH-1:0] PRDATA;	
	logic [`DATA_WIDTH/8-1:0]PSTRB;
	logic 		PSEL;
	logic 		PENABLE;
	logic 		PWRITE;
	logic 		PREADY;
	logic 		PSLVERR;
	logic 		PRESET_N;

	
	
	//master clocking block
	clocking master_cb @(posedge PCLK);
		output PADDR, PSEL, PENABLE, PWRITE, PWDATA, PSTRB,PRESET_N;
		input  PRDATA, PREADY;
	endclocking: master_cb
	
	//slave clocking block
//	clocking slave_cb @(posedge PCLK);
//		input  PADDR, PSEL, PENABLE, PWRITE, PWDATA;
//		output PRDATA, PREADY;
//	endclocking: slave_cb
	
  //master modport to define directions of master
	modport master(	input  PRDATA, PREADY,PSTRB,
					output PADDR, PSEL, PENABLE, PWRITE, PWDATA,PRESET_N	);
	
  //slave modport to define directions of slave
//	modport slave(	input  PADDR, PSEL, PENABLE, PWRITE, PWDATA,PRESET_N,
//					output PRDATA, PREADY);
 



 property penable_after_psel;
	@(posedge PCLK)(PSEL&& !PENABLE)|=>PENABLE;
 endproperty

 assert  property(penable_after_psel)
 else `uvm_error("[ASSERTION]","  penable did not asserted after  psel")


//=============================================================================

property pslverr_check;
	@(posedge PCLK)(PSEL && PENABLE && PADDR>63 )|=> (PSLVERR && PREADY);
endproperty

assert property(pslverr_check)
else  `uvm_error("[ASSERTION]"," plsverr not  aserted when addr>64 ")
//=============================================================================
property psel_stable_until_ready;
    @(posedge PCLK) (PSEL && !PREADY) |=> PSEL;
endproperty

assert property(psel_stable_until_ready)
else `uvm_error("ASSERTION","psel deasserted befor pready")
//=============================================================================

property addr_stable;
	@(posedge PCLK) (PSEL && PENABLE && !PREADY  )|=>$stable(PADDR);
endproperty

assert property(addr_stable)
else `uvm_error("ASSERTION","addr changed in mid transfer")

//=============================================================================

property pwdata_stable;
	@(posedge PCLK) (PSEL && PWRITE && !PREADY  )|=>$stable(PWDATA);
endproperty


assert property(pwdata_stable)
else `uvm_error("ASSERTION","addr changed in mid transfer")

//=============================================================================

property penable_deasserted_after_pready;
	@(posedge PCLK)PREADY|=>(!PSEL);
endproperty

assert property(penable_deasserted_after_pready)
else `uvm_error("ASSERTION","psel did not deasserted after pready")

//=============================================================================

property pstrb_nonzero_on_write;
    @(posedge PCLK) PWRITE |=> (PSTRB != 0);
//    @(posedge PCLK) PWRITE |-> $stable(PSTRB);
endproperty

assert property(pstrb_nonzero_on_write)
else `uvm_error("ASSERTION","pstrob became 0 during write ")

endinterface // end of the interface

`endif



