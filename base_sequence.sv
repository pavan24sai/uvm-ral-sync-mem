class base_sequence extends uvm_sequence#(packet);
	`uvm_object_utils(base_sequence)
	
	int unsigned pkt_count;

	function new (string name="base_sequence");
		super.new(name);
		set_automatic_phase_objection(1);//uvm-1.2 only
	endfunction

	extern virtual task pre_start();
	extern virtual task body();
endclass

task base_sequence::pre_start();
	string str;
	if(!uvm_config_db #(int):: get(this.get_sequencer(),"","item_count",pkt_count))
	  begin
		`uvm_warning(get_full_name(),"Packet count is not set hence generating 1 transaction")
	   pkt_count=1;
	end
	  
	`uvm_info("PKT_CNT",$sformatf("Packet count in sequence=%0d",pkt_count),UVM_NONE)
endtask

task base_sequence::body();
      repeat(pkt_count) begin
       `uvm_do(req); 
      end
endtask

