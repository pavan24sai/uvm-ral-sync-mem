class driver extends uvm_driver#(packet);
`uvm_component_utils(driver)

bit [31:0] pkt_id;
virtual memory_if.tb vif;
bit send_resp;

  function new (string name="driver",uvm_component parent);
	super.new(name,parent);
endfunction

extern virtual task run_phase(uvm_phase phase);
extern virtual function void connect_phase(uvm_phase phase);
extern virtual task write(input packet pkt);
extern virtual task read(input packet pkt);
extern virtual task drive_reset();
extern virtual task drive(packet pkt);
extern virtual task config_reg_write(packet pkt);
extern virtual task config_reg_read(packet pkt);
extern virtual task drive_stimulus(packet pkt);
endclass

task driver::run_phase(uvm_phase phase);
  
forever begin
  //phase.raise_objection(this,"raised objection from driver");
 seq_item_port.get_next_item(req);
 pkt_id++;
 drive(req);
 seq_item_port.item_done();
  `uvm_info("driver",$sformatf("Driver:: %0s Transaction %0d Done",req.mode.name(),pkt_id),UVM_MEDIUM);
  
end

endtask

task driver::drive(packet pkt);
    case (req.mode) 
    RESET         : drive_reset();
    CFG_REG_WRITE : config_reg_write(req);
    CFG_REG_READ  : config_reg_read(req);
    default       : drive_stimulus(req);
endcase
endtask
  
task driver::drive_stimulus(packet pkt);
write(req);
if(send_resp==1'b1) begin
    rsp=packet::type_id::create("rsp",this);
    rsp.slv_rsp=vif.slv_rsp == 1'b1 ? OK : ERROR ;
    rsp.set_id_info(req);
    seq_item_port.put_response(rsp);
end
read(req);
endtask


function void driver::connect_phase(uvm_phase phase);
    super.connect_phase(phase);
	uvm_config_db#(bit)::get(this,"", "set_resp_for_drvr",send_resp );
  
	  uvm_config_db#(virtual memory_if.tb)::get(get_parent(),"","drvr_if",vif);
  
  if( vif == null) begin 
    `uvm_fatal("VIF_ERR","Virtual interface in driver is NULL ");
  end
  
endfunction

task driver::write(input packet pkt);
@(vif.cb);
  `uvm_info("DRV_WS"," Write transaction started...",UVM_FULL);
vif.cb.wr      <= 1'b1;
vif.cb.addr    <= pkt.addr;
vif.cb.wdata   <= pkt.data;
@(vif.cb);
vif.cb.wr<=1'b0; 

  `uvm_info("DRV_WE",$sformatf("Write transaction ended with addr=%0d data=%0d",pkt.addr,pkt.data) ,UVM_HIGH);
endtask

task driver::read(input packet pkt);
  `uvm_info("RD_S"," Read transaction started...",UVM_FULL);
vif.cb.rd      <= 1'b1;
vif.cb.addr    <= pkt.addr;
@(vif.cb);
vif.cb.rd  <= 1'b0;
  `uvm_info("RD_E",$sformatf("Read transaction ended with addr=%0d ",pkt.addr) ,UVM_HIGH);
endtask

task driver::drive_reset();
  `uvm_info("RST","Reset transaction started...",UVM_FULL);
vif.reset      <= 1'b1;
repeat (2) @(vif.cb);
vif.reset      <= 1'b0;
  `uvm_info("RST","Reset transaction ended ",UVM_HIGH);
endtask

task driver::config_reg_write(packet pkt);
  `uvm_info("CSR_W","Configuration WRITE transaction started...",UVM_FULL);
vif.cb.addr <= pkt.addr;
vif.cb.wdata <= pkt.data;
vif.cb.wr <= 1'b1;
repeat (2) @(vif.cb);
vif.cb.wr <= 1'b0;
  `uvm_info("CSR_W","Configration WRITE transaction ended ",UVM_HIGH);
endtask

task driver::config_reg_read(packet pkt);
  `uvm_info("CSR_RD","Configuration READ transaction started...",UVM_FULL);
vif.cb.addr <= pkt.addr;
vif.cb.rd <= 1'b1;
repeat (2) @(vif.cb);
vif.cb.rd <= 1'b0;
  pkt.data=vif.cb.rdata;
  `uvm_info("CSR_RD","Configration READ transaction ended ",UVM_HIGH);
endtask

