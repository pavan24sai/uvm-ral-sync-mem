class mem_test1 extends base_test;
`uvm_component_utils(mem_test1)

	function new (string name="mem_test1",uvm_component parent=null);
		super.new(name,parent);
	endfunction

	extern virtual function void build_phase(uvm_phase phase);
	extern virtual function void connect_phase(uvm_phase phase);
	extern virtual function void end_of_elaboration_phase(uvm_phase phase);
	extern virtual function void start_of_simulation_phase(uvm_phase phase);
endclass	

function void mem_test1::build_phase(uvm_phase phase);
	super.build_phase(phase);
	uvm_config_db#(int)::set(this,"env.m_agent.seqr", "item_count", 10);
	uvm_config_db#(bit)::set(this,"env.m_agent.drvr", "set_resp_for_drvr", 1'b1);
	uvm_config_db#(bit)::set(this,"env","enable_coverage",1'b1);
	uvm_config_db#(uvm_object_wrapper)::set(this,"env.m_agent.seqr.reset_phase","default_sequence",reset_sequence::get_type());
	uvm_config_db#(uvm_object_wrapper)::set(this,"env.m_agent.seqr.configure_phase","default_sequence",config_sequence::get_type());
	uvm_config_db#(uvm_object_wrapper)::set(this,"env.m_agent.seqr.main_phase","default_sequence",rw_sequence::get_type());
	uvm_config_db#(uvm_object_wrapper)::set(this,"env.m_agent.seqr.shutdown_phase","default_sequence",shutdown_sequence::get_type());
endfunction

function void mem_test1::end_of_elaboration_phase(uvm_phase phase);
	super.end_of_elaboration_phase(phase);
	uvm_root::get().print_topology();
endfunction