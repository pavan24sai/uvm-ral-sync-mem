vlib work
vdel -all
vlib work

vlog -work work -sv -stats=none +incdir+D:/Softwares/uvm-1.2/src D:/Softwares/uvm-1.2/src/uvm_pkg.sv testbench.sv +define+UVM_CMDLINE_NO_DPI +define+UVM_REGEX_NO_DPI +define+UVM_NO_DPI
vsim -voptargs="+acc" +UVM_TESTNAME=mem_test1 work.top
run -all