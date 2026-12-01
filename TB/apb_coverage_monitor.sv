`ifndef apb_coverage
`define apb_coverage
`include "uvm_macros.svh"
import uvm_pkg::*;
import apb_pkg::*;
`include "tb_defines.sv"

class apb_coverage_monitor extends uvm_subscriber#(apb_base_seq_item);
	`uvm_component_utils(apb_coverage_monitor)

	apb_base_seq_item item;

	localparam MAX_POSS_ADDR = 2**`ADDR_WIDTH-1;

	localparam logic [63:0] DATA_BOUND_1 = (2**`DATA_WIDTH)/4;	
	localparam logic [63:0] DATA_BOUND_2 = 2*((2**`DATA_WIDTH)/4); 
	localparam logic [63:0] DATA_BOUND_3 = 3*((2**`DATA_WIDTH)/4);
	localparam logic [63:0] DATA_BOUND_4 = 4*((2**`DATA_WIDTH)/4);

	covergroup apb_cg;
		ADDRESS:coverpoint item.addr{
					option.auto_bin_max=`APB_RAM_SIZE;
					bins valid_addr[`APB_RAM_SIZE]= {[`APB_RAM_SIZE-1:0]} iff(`APB_RAM_SIZE < MAX_POSS_ADDR);
					ignore_bins out_of_bound_addr[] = {[MAX_POSS_ADDR:`APB_RAM_SIZE]} iff(`APB_RAM_SIZE < MAX_POSS_ADDR);
				}
		
		WDATA: coverpoint item.wdata{
			bins low_val_data = {[DATA_BOUND_1-1:0]};
			bins mid_val_data = {[DATA_BOUND_2-1 : DATA_BOUND_1]};
			bins mid_high_val_data = {[DATA_BOUND_3-1:DATA_BOUND_2]};		   
			bins high_val_data   = {[DATA_BOUND_4-1 : DATA_BOUND_3]};		
			}
		RDATA: coverpoint item.rdata{
			bins low_val_data = {[DATA_BOUND_1-1:0]};
			bins mid_val_data = {[DATA_BOUND_2-1 : DATA_BOUND_1]};
			bins mid_high_val_data = {[DATA_BOUND_3-1:DATA_BOUND_2]};		   
			bins high_val_data   = {[DATA_BOUND_4-1 : DATA_BOUND_3]};		
			}
		APB_TRANS: coverpoint item.apb_tr{
			bins  WRITE_TR = {1};
			bins  READ_TR  = {0};	
			}
		PSTRB: coverpoint item.pstrb{
			bins all_bytes= {4'b1111};
      			bins upp_bytes= {4'b1100};
      			bins lower_bytes= {4'b0011};
      			bins byte_0={4'b0001};
      			bins byte_1={4'b0010};
			bins byte_2={4'b0100};
			bins byte_3={4'b1000};
			}
		PSLAVERR: coverpoint item.pslverr{
			bins error_response={1};
			bins normal_respose={0};
			}

		PLSLVERR_ADDR_CROSS: cross PSLAVERR, ADDRESS{
			ignore_bins error_exclude= binsof(PSLAVERR.error_response);
			}

		ADDR_WRITE_READ_CROSS : cross ADDRESS , APB_TRANS;/* {bins read = binsof(APB_TRANS.READ_TR);}*/

//	WRITE_CROSS : cross ADDRESS, WDATA, APB_TRANS; /*{bins write =binsof(APB_TRANS.WRITE_TR);}*/


	endgroup
	//	apb_cg cg;
	function new(string name = "apb_coverage_monitor", uvm_component parent=null);
		super.new(name,parent);
		$display("DEBUG BOUNDS: B1=%0d B2=%0d B3=%0d B4=%0d", DATA_BOUND_1, DATA_BOUND_2, DATA_BOUND_3, DATA_BOUND_4);
		apb_cg = new();
	
	endfunction

	virtual function void write(apb_base_seq_item t);
		item = apb_base_seq_item::type_id::create("item");
		
		item.addr = t.addr;
		item.wdata = t.wdata;
		item.rdata = t.rdata;
		item.apb_tr = t.apb_tr;
		item.pstrb=t.pstrb;
		item.pslverr=t.pslverr;
		
		


		apb_cg.sample();
	endfunction:write

	


endclass:apb_coverage_monitor
`endif
