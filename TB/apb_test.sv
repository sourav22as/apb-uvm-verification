//Top level test class that instanties environment , configurations and start stimulus

`ifndef apb_test
`define apb_test
`include "uvm_macros.svh"
import uvm_pkg::*;
import apb_pkg::*;

class apb_test_lib extends uvm_test;
 	`uvm_component_utils(apb_test_lib)
	
	apb_env env;
	apb_master_config 	m_apb_master_config;
	apb_env_config		d_apb_env_config;
	
	virtual apb_if vif;
	
  function new(string name = "apb_test_lib", uvm_component parent = null);
  //call the base class constructor
	  super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
	  super.build_phase(phase);
      env = apb_env::type_id::create("env", this);	
	  m_apb_master_config = apb_master_config::type_id::create("m_apb_master_config"); 	
	  d_apb_env_config = apb_env_config::type_id::create("d_apb_env_config");	
		
	  uvm_config_db#(apb_master_config)::set(null, "","apb_master_config", m_apb_master_config);
	  uvm_config_db#(apb_env_config)::set(null,"","apb_env_config",d_apb_env_config);
	
	  if (!uvm_config_db#(virtual apb_if)::get(this, "", "apb_vif", vif)) begin
		  `uvm_fatal(get_full_name(), "No virtual interface specified for this test instance")
	  end 
  endfunction
	
	function void end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology();
	endfunction

endclass

class apb_test extends apb_test_lib;

	//Register with factory
	`uvm_component_utils(apb_test)
  
		
	apb_master_seq master_seq;
  
  //constructor for the class
  function new(string name = "apb_test", uvm_component parent = null);
  //call the base class constructor
	  super.new(name, parent);
  endfunction
  


task run_phase( uvm_phase phase );
	  super.run_phase(phase);
	  master_seq = apb_master_seq::type_id::create("master_seq");

	  phase.raise_objection( this, "Starting apb_test run phase" );
	  repeat(1) begin
			  master_seq.start(env.master_agent.m_sequencer);
	  end	
	  #100ns;
	  phase.drop_objection( this , "Finished apb_test in run phase" );
  endtask	

endclass // end of the class

class apb_test_wr extends apb_test_lib;
	`uvm_component_utils(apb_test_wr)

	apb_master_write_seq master_write_seq;

  function new(string name = "apb_test_wr", uvm_component parent = null);
  //call the base class constructor
	  super.new(name, parent);
  endfunction
task run_phase( uvm_phase phase );
	  super.run_phase(phase);
	  master_write_seq = apb_master_write_seq::type_id::create("master_write_seq");

	  phase.raise_objection( this, "Starting apb_test run phase" );
	  repeat(1) begin
			  master_write_seq.start(env.master_agent.m_sequencer);
	  end	
	  #100ns;
	  phase.drop_objection( this , "Finished apb_test in run phase" );
  endtask

endclass

class apb_test_rd extends apb_test_lib;
	`uvm_component_utils(apb_test_rd)

	apb_master_read_seq master_read_seq;

  function new(string name = "apb_test_rd", uvm_component parent = null);
  //call the base class constructor
	  super.new(name, parent);
  endfunction
task run_phase( uvm_phase phase );
	  super.run_phase(phase);
	  master_read_seq = apb_master_read_seq::type_id::create("master_read_seq");

	  phase.raise_objection( this, "Starting apb_test run phase" );
	  repeat(1) begin
			  master_read_seq.start(env.master_agent.m_sequencer);
	  end	
	  #100ns;
	  phase.drop_objection( this , "Finished apb_test in run phase" );
  endtask


endclass

	//
class apb_test_error extends apb_test_lib;
	`uvm_component_utils(apb_test_error)

	apb_master_error_seq master_error_seq;

  function new(string name = "apb_test_error", uvm_component parent = null);
  //call the base class constructor
	  super.new(name, parent);
  endfunction
task run_phase( uvm_phase phase );
	  super.run_phase(phase);
	  master_error_seq = apb_master_error_seq::type_id::create("master_error_seq");

	  phase.raise_objection( this, "Starting apb_test run phase" );
	  repeat(1) begin
			  master_error_seq.start(env.master_agent.m_sequencer);
	  end	
	  #100ns;
	  phase.drop_objection( this , "Finished apb_test in run phase" );
  endtask


endclass

class apb_test_raw extends apb_test_lib;
	`uvm_component_utils(apb_test_raw)
	apb_master_raw_seq master_raw_seq;
	function new(string name = "apb_test_raw", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	task run_phase( uvm_phase phase );
		super.run_phase(phase);
		master_raw_seq = apb_master_raw_seq::type_id::create("master_raw_seq");
		phase.raise_objection( this, "Starting apb_test_raw" );
		master_raw_seq.start(env.master_agent.m_sequencer);
		#100ns;
		phase.drop_objection( this , "Finished apb_test_raw" );
	endtask
endclass

class apb_test_wait extends apb_test_lib;
	`uvm_component_utils(apb_test_wait)
	apb_master_seq master_seq;
	function new(string name = "apb_test_wait", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		// Configure DUT to have wait states via config_db or factory override
		// Since DUT parameters are in TB top, we might need to use factory override if supported
		// Or assume DUT is already configured with randomized waits
	endfunction
	task run_phase( uvm_phase phase );
		super.run_phase(phase);
		master_seq = apb_master_seq::type_id::create("master_seq");
		phase.raise_objection( this, "Starting apb_test_wait" );
		master_seq.start(env.master_agent.m_sequencer);
		#100ns;
		phase.drop_objection( this , "Finished apb_test_wait" );
	endtask
endclass

class apb_test_no_wait extends apb_test_lib;
	`uvm_component_utils(apb_test_no_wait)

	apb_master_seq master_seq;
	function new(string name = "apb_test_no_wait", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	task run_phase( uvm_phase phase );
		super.run_phase(phase);
		master_seq = apb_master_seq::type_id::create("master_seq");
		phase.raise_objection( this, "Starting apb_test_no_wait" );
		master_seq.start(env.master_agent.m_sequencer);
		#100ns;
		phase.drop_objection( this , "Finished apb_test_no_wait" );
	endtask
endclass

class apb_test_pstrb extends apb_test_lib;
	`uvm_component_utils(apb_test_pstrb)
	apb_master_strb_seq master_strb_seq;
	function new(string name = "apb_test_pstrb", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	task run_phase( uvm_phase phase );
		super.run_phase(phase);
		master_strb_seq = apb_master_strb_seq::type_id::create("master_strb_seq");
		phase.raise_objection( this, "Starting apb_test_pstrb" );
		master_strb_seq.start(env.master_agent.m_sequencer);
		#100ns;
		phase.drop_objection( this , "Finished apb_test_pstrb" );
	endtask
endclass

class apb_test_pstrb_verify extends apb_test_lib;
    `uvm_component_utils(apb_test_pstrb_verify)

    apb_master_pstrb_verify_seq pstrb_verify_seq;

    function new(string name = "apb_test_pstrb_verify", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        pstrb_verify_seq = apb_master_pstrb_verify_seq::type_id::create("pstrb_verify_seq");
        phase.raise_objection(this, "Starting apb_test_pstrb_verify");
        pstrb_verify_seq.start(env.master_agent.m_sequencer);
        #100ns;
        phase.drop_objection(this, "Finished apb_test_pstrb_verify");
    endtask

endclass


class apb_test_multiple_write extends apb_test_lib;

	`uvm_component_utils(apb_test_multiple_write)

	function new(string name="apb_test_multiple_write", uvm_component parent=null);
		super.new(name,parent);
	endfunction

	apb_master_multiple_write multiple_write;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		multiple_write=apb_master_multiple_write::type_id::create("multiple_write");
		phase.raise_objection(this,"starting apb_master_multiple_write");
		multiple_write.start(env.master_agent.m_sequencer);
		#100ns;
		phase.drop_objection(this,"finished apb_master_multiple_write");
	endtask


endclass


class apb_test_reset extends apb_test_lib;
	`uvm_component_utils(apb_test_reset)

	function new(string name="apb_test_reset", uvm_component parent =null);
		super.new(name, parent);

	endfunction

//	virtual apb_if vif;

	apb_master_raw_seq raw_seq;

/*	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db#(virtual apb_if vif)::get(this,"*","apb_if",vif))begin
			`uvm_fatal(get_full_name(), "No virtual interface specified for apb_master_driver")

	endfunction

*/
	task run_phase(uvm_phase phase)	;
		super.run_phase(phase);
		raw_seq=apb_master_raw_seq::type_id::create("raw_seq");
		phase.raise_objection(this);
		fork
			raw_seq.start(env.master_agent.m_sequencer);
		begin
			@(posedge vif.PCLK)
			#150 vif.PRESET_N=1;
			@(posedge vif.PCLK)
			#20 vif.PRESET_N=0;
		end
		join
		#100ns;
		phase.drop_objection(this);

		
			
	//	join
		
	endtask
endclass
`endif
