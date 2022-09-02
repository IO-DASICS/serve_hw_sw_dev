
source [file join $script_dir "prj_setup.tcl"]

set bd_design ${component}

# add top module of ROLE region
add_files -norecurse -fileset sources_1 ${script_dir}/../shell/${board}/fpga/sources/hdl/${bd_design}.v

source ${script_dir}/../shell/${board}/fpga/scripts/${bd_design}.tcl
	
set_property synth_checkpoint_mode None [get_files ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/${bd_design}/${bd_design}.bd]
generate_target all [get_files ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/${bd_design}/${bd_design}.bd]
	
make_wrapper -files [get_files ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/${bd_design}/${bd_design}.bd] -top
exec cp -r ./${project_name}/${target_path}/${project_name}.gen/sources_1/bd/${bd_design} \
    ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/
import_files -force -norecurse -fileset sources_1 ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/${bd_design}/hdl/${bd_design}_wrapper.v
	
validate_bd_design
save_bd_design
close_bd_design ${bd_design}
	
# synthesizing role design
synth_design -top ${bd_design}_top -part ${device} -mode out_of_context
	
# write checkpoint
write_checkpoint -force ${dcp_dir}/${bd_design}.dcp

# Remove block design files from project
remove_files -fileset sources_1 ${bd_design}_wrapper.v
remove_files [get_files ./${project_name}/${target_path}/${project_name}.srcs/sources_1/bd/${bd_design}/${bd_design}.bd]

