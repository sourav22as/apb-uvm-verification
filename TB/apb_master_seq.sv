//define apb_master sequence class
`ifndef apb_master_seq
`define apb_master_seq
`include "uvm_macros.svh"
import uvm_pkg::*;
import apb_pkg::*;

class apb_master_seq extends uvm_sequence#(apb_base_seq_item);
  
  //register the class with uvm factory
	`uvm_object_utils(apb_master_seq)
  
  //constructor
  function new(string name ="apb_master_seq");
    //call thebase class constructor
	  super.new(name);
  endfunction

  //task for defining the sequence body
  task body();
    //declare an instance of the apb_base_sequence item transaction
	  apb_base_seq_item m_apb_base_seq_item;
  apb_base_seq_item trx;	  
    //create 10 random apb master sequences and send to master driver
    int i=0;
     trx = apb_base_seq_item::type_id::create("trx");
     assert (trx.randomize() );
  	repeat(80) begin
      //create a new instance of the apb_base_seq_item transaction
		 m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
		  start_item(m_apb_base_seq_item);          //start the transaction item
		  assert (m_apb_base_seq_item.randomize() );   //randomize the transaction item
		  m_apb_base_seq_item.addr=trx.addr_ary[i];
		  i=(i<`APB_RAM_SIZE-1)?i+1:0;
		 // if(i==20 ||i ==41)$display("addr_ary[%d]:%d",i,m_apb_base_seq_item.addr_ary[i]);
		 `uvm_info(get_name,$sformatf("addr_ary:%p",m_apb_base_seq_item.addr_ary),UVM_NONE)
		  finish_item(m_apb_base_seq_item);         //finish the transaction item
     // `uvm_do(m_apb_base_seq_item)
	  end
  endtask
	
endclass  // end of the class

class apb_master_write_seq extends uvm_sequence#(apb_base_seq_item);
  
  //register the class with uvm factory
	`uvm_object_utils(apb_master_write_seq)
  
  //constructor
  function new(string name ="apb_master_write_seq");
    //call thebase class constructor
	  super.new(name);
  endfunction

  //task for defining the sequence body
  task body();
    //declare an instance of the apb_base_sequence item transaction
	  apb_base_seq_item m_apb_base_seq_item;	
    //create 10 random apb master sequences and send to master driver
  	repeat(20) begin
      //create a new instance of the apb_base_seq_item transaction
		  m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
//		  start_item(m_apb_base_seq_item);          //start the transaction item
//		  assert (m_apb_base_seq_item.randomize());   //randomize the transaction item
//	  m_apb_base_seq_item.apb_tr = apb_base_seq_item::READ;
//	  finish_item(m_apb_base_seq_item);         //finish the transaction item
      `uvm_do_with(m_apb_base_seq_item,{apb_tr == apb_base_seq_item::WRITE;pstrb==4'b1111;})
	  end
  endtask
	
endclass

class apb_master_multiple_write extends uvm_sequence#(apb_base_seq_item);
  
  //register the class with uvm factory
	`uvm_object_utils( apb_master_multiple_write)
  
  //constructor
  function new(string name =" apb_master_multiple_write");
    //call thebase class constructor
	  super.new(name);
  endfunction

  //task for defining the sequence body
  task body();
    //declare an instance of the apb_base_sequence item transaction
	  apb_base_seq_item m_apb_base_seq_item;	
	
	  bit [31:0]local_addr;
	  bit [31:0]local_data;

  	repeat(20) begin
      //create a new instance of the apb_base_seq_item transaction
      		local_data=$urandom();
		m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
		  
//		  start_item(m_apb_base_seq_item);          //start the transaction item
//		  assert (m_apb_base_seq_item.randomize());   //randomize the transaction item
//	  m_apb_base_seq_item.apb_tr = apb_base_seq_item::READ;
//	  finish_item(m_apb_base_seq_item);         //finish the transaction item
     		 `uvm_do_with(m_apb_base_seq_item,{apb_tr == apb_base_seq_item::WRITE;pstrb==4'b1111;})
      		


		start_item(m_apb_base_seq_item);
	   	m_apb_base_seq_item.apb_tr=apb_base_seq_item::WRITE;
		m_apb_base_seq_item.wdata=local_data;
	   	finish_item(m_apb_base_seq_item);

		start_item(m_apb_base_seq_item);
	   	m_apb_base_seq_item.apb_tr=apb_base_seq_item::READ;
	   	finish_item(m_apb_base_seq_item);
	  end
  endtask
	
endclass



 class apb_master_read_seq extends uvm_sequence#(apb_base_seq_item);
  
  //register the class with uvm factory
	`uvm_object_utils(apb_master_read_seq)
  
  //constructor
  function new(string name ="apb_master_read_seq");

    //call thebase class constructor
	  super.new(name);
  endfunction

  //task for defining the sequence body
  task body();
    //declare an instance of the apb_base_sequence item transaction
	  apb_base_seq_item m_apb_base_seq_item;	
    //create 10 random apb master sequences and send to master driver
  	repeat(20) begin
      //create a new instance of the apb_base_seq_item transaction
		  m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
//		  start_item(m_apb_base_seq_item);          //start the transaction item
//		  assert (m_apb_base_seq_item.randomize());   //randomize the transaction item
//	  m_apb_base_seq_item.apb_tr = apb_base_seq_item::READ;
//	  finish_item(m_apb_base_seq_item);         //finish the transaction item
      `uvm_do_with(m_apb_base_seq_item,{apb_tr == apb_base_seq_item::READ;pstrb==4'b1111;})
	  end
  endtask
	
endclass 

 class apb_master_error_seq extends uvm_sequence#(apb_base_seq_item);
  
  //register the class with uvm factory
	`uvm_object_utils(apb_master_error_seq)
  
  //constructor
  function new(string name ="apb_master_error_seq");

    //call thebase class constructor
	  super.new(name);
  endfunction

  //task for defining the sequence body
  task body();
    //declare an instance of the apb_base_sequence item transaction
	  apb_base_seq_item m_apb_base_seq_item;	
    //create 10 random apb master sequences and send to master driver
  	repeat(20) begin
      //create a new instance of the apb_base_seq_item transaction
		  m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
//		  start_item(m_apb_base_seq_item);          //start the transaction item
//		  assert (m_apb_base_seq_item.randomize());   //randomize the transaction item
//	  m_apb_base_seq_item.apb_tr = apb_base_seq_item::READ;
//	  finish_item(m_apb_base_seq_item);         //finish the transaction item
      `uvm_do_with(m_apb_base_seq_item,{addr >63;pstrb==4'b1111;})
	  end
  endtask
	
endclass 

/*class apb_master_raw_seq extends uvm_sequence#(apb_base_seq_item);
  `uvm_object_utils(apb_master_raw_seq)
  function new(string name ="apb_master_raw_seq");
	  super.new(name);
  endfunction

  task body();
	  apb_base_seq_item m_apb_base_seq_item;	
	  apb_base_seq_item trx;
	  bit [31:0] local_addr;
	  bit [31:0] local_data;
	  int i=0;
          trx = apb_base_seq_item::type_id::create("trx");
	  assert(trx.randomize());
  	repeat(70) begin
		  m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
		  
		  // Step 1: Write to a random address
		 // `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::WRITE; addr < 64;pstrb==4'b1111;})
	
		  start_item(m_apb_base_seq_item);          //start the transaction item
		  assert (m_apb_base_seq_item.randomize() with {apb_tr == apb_base_seq_item::WRITE;} );   //randomize the transaction item
		  m_apb_base_seq_item.addr=trx.addr_ary[i];
		  
		 
		  finish_item(m_apb_base_seq_item);

		  local_addr = trx.addr_ary[i];
		  local_data = m_apb_base_seq_item.wdata;
		i=(i<`APB_RAM_SIZE-1)?i+1:0;
		  // Step 2: Read from the same address to verify
		  `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::READ; addr == local_addr;})
		  
	  end
  endtask
endclass*/

class apb_master_raw_seq extends uvm_sequence#(apb_base_seq_item);
  `uvm_object_utils(apb_master_raw_seq)
  function new(string name ="apb_master_raw_seq");
	  super.new(name);
  endfunction

  task body();
	  apb_base_seq_item m_apb_base_seq_item;	
	  apb_base_seq_item trx;
	  bit [31:0] local_addr=32'd0;
	  bit [31:0] local_data;
	  
          
  	repeat(70) begin
		  m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
		  
		  // Step 1: Write to a random address
		 `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::WRITE; addr < 64;pstrb==4'b1111;addr == local_addr;})
	
		  
		  local_data = m_apb_base_seq_item.wdata;
	
		  // Step 2: Read from the same address to verify
		  `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::READ; addr == local_addr;})

		  local_addr = local_addr+1;
	  end
  endtask
endclass

class apb_master_strb_seq extends uvm_sequence#(apb_base_seq_item);
    `uvm_object_utils(apb_master_strb_seq)

    function new(string name = "apb_master_strb_seq");
        super.new(name);
    endfunction

    task body();
        apb_base_seq_item m_apb_base_seq_item;  
        repeat(10) begin
            m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");  
            `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::WRITE; addr < 64; pstrb != 4'b0000;}) 

           // m_apb_base_seq_item = apb_base_seq_item::type_id::create("m_apb_base_seq_item");
           // `uvm_do_with(m_apb_base_seq_item, {apb_tr == apb_base_seq_item::READ; addr < 64;})
	   start_item(m_apb_base_seq_item);
	   m_apb_base_seq_item.apb_tr=apb_base_seq_item::READ;
	   finish_item(m_apb_base_seq_item);
        end
    endtask

endclass


class apb_master_pstrb_verify_seq extends uvm_sequence#(apb_base_seq_item);
    `uvm_object_utils(apb_master_pstrb_verify_seq)

    function new(string name = "apb_master_pstrb_verify_seq");
        super.new(name);
    endfunction

    task body();
        apb_base_seq_item item;
        bit [31:0]  target_addr;
        bit [31:0] first_wdata;
        bit [31:0] second_wdata;
	//bit [3:0] pstrb_data;

        repeat(10) begin

       
            target_addr  = $urandom_range(0, 60) & 8'hFC; 
            first_wdata  = $urandom();
            second_wdata = $urandom();


            item = apb_base_seq_item::type_id::create("item");
            `uvm_do_with(item, {
                apb_tr == apb_base_seq_item::WRITE;
                addr   == target_addr;
                wdata  == first_wdata;
                pstrb  == 4'b1111;
            })


            item = apb_base_seq_item::type_id::create("item");
            `uvm_do_with(item, {
                apb_tr == apb_base_seq_item::WRITE;
                addr   == target_addr;
                wdata  == second_wdata;
                pstrb  == 4'b0100;
            })


            item = apb_base_seq_item::type_id::create("item");
            `uvm_do_with(item, {
                apb_tr == apb_base_seq_item::READ;
                addr   == target_addr;
            })

        end 

    endtask

endclass
`endif
