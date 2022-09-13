#========================================================
# Vivado project auto run script for mpsoc_kvs_platform
# Based on Vivado 2019.1
# Author: Yisong Chang (changyisong@ict.ac.cn)
# Date: 19/05/2020
#========================================================

# parsing argument
if {$argc != 5} {
	puts "Error: The argument should be hw_act val output_dir"
	exit
} else {
	set act [lindex $argv 0]
	set val [lindex $argv 1]
	set out_dir [lindex $argv 2]
	set board [lindex $argv 3]
	set prj_param [lindex $argv 4]
}

set script_dir [file dirname [info script]]

set prj_loc  [lindex ${prj_param} 0]
set prj_name [lindex ${prj_param} 1]

if {${prj_name} == "shell"} {
	set design_dir ${script_dir}/../shell/${board}/scripts
} else {
	set design_dir ${script_dir}/../../${prj_loc}/${prj_name}/scripts
}

set target ${prj_name}

if {${prj_name} == "shell"} {
	set type      [lindex $val 0]
	set component [lindex $val 1]
} else {
	set target_design [lindex $val 0] 
	set target_region [lindex $val 1]
}

if { [file exists ${design_dir}/flow_setup.tcl] == 1 } {
	source [file join $design_dir "flow_setup.tcl"]
} else {
	set flow_dir ${design_dir}/flow
}

source [file join $script_dir "board/${board}.tcl"]
source [file join $script_dir "prologue.tcl"]

#====================
# Main flow
#====================
if {$act == "prj_gen"} {
	# project setup
	source [file join $script_dir "prj_setup.tcl"]
	source [file join $design_dir "prj_setup.tcl"]
	
	# Generate HDF
	write_hwdef -force -file ${out_dir}/system.hdf
	
	close_project

} elseif {$act == "run_syn"} {
	open_project ${prj_file}

	source [file join $flow_dir "synth.tcl"]

	close_project

} elseif {$act == "bit_gen"} {
	# Design optimization
	source [file join $flow_dir "opt.tcl"]
	# Placement
	source [file join $flow_dir "place.tcl"]
	# routing
	source [file join $flow_dir "route.tcl"]
	# bitstream generation
	if {${prj_name} == "shell"} {
		write_bitstream -force ${out_dir}/system.bit
		if { [file exists $flow_dir/shell_gen.tcl] == 1} {
			source [file join $flow_dir "shell_gen.tcl"]
		}
	}

} elseif {$act == "dcp_chk"} {
	set dcp_obj [lindex $val 2]
	if {${dcp_obj} != "synth" && ${dcp_obj} != "place" && ${dcp_obj} != "route"} {
		puts "Error: Please specify the name of .dcp file to be opened"
		exit
	}
	open_checkpoint ${dcp_dir}/${dcp_obj}.dcp

} else {
	source [file join $design_dir "$act.tcl"]
}
