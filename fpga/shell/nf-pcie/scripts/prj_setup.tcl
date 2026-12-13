# add custom_cpu source HDL files
add_files -norecurse -fileset sources_1 ${script_dir}/../shell/${board}/fpga/sources/hdl/

add_files -fileset sources_1 ${script_dir}/../../dbchecker/build/

# Chisel may emit SystemVerilog immediate assertions even though the generated
# top-level file uses a .v suffix.  Vivado otherwise parses it as Verilog and
# rejects those assertions during full-design synthesis.
set dbchecker_generated [get_files -quiet -filter {NAME =~ */dbchecker/build/DBChecker.v}]
if {[llength ${dbchecker_generated}] != 1} {
    error "Expected exactly one generated DBChecker.v, found [llength ${dbchecker_generated}]"
}
set_property file_type SystemVerilog ${dbchecker_generated}

# set ip_repo
set_property ip_repo_paths ${script_dir}/../shell/${board}/vscode-op [current_fileset]
update_ip_catalog -rebuild

# setup block design
set bd_design mpsoc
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

# setup top module
set_property top mpsoc_wrapper [get_filesets sources_1]

# add constraints files
set main_constraints ${script_dir}/../shell/${board}/fpga/constraints/top.xdc
add_files -fileset constrs_1 -norecurse ${main_constraints}

set ddr_constraints ${script_dir}/../shell/${board}/fpga/constraints/ddr4_mig_phy_loc.xdc
add_files -fileset constrs_1 -norecurse ${ddr_constraints}
