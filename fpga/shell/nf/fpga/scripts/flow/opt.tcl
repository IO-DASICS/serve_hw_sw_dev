# open synthesis checkpoint
open_checkpoint ${dcp_dir}/synth.dcp

# Read pblock partition constraints
set floorplan_constraints ${script_dir}/../shell/${board}/fpga/constraints/floorplan_${role_num}_role.xdc
read_xdc ${floorplan_constraints}

# Create partial reconfigurable regions
set i 0
while {$i < ${role_num}} {
  set_property HD.RECONFIGURABLE true [get_cells mpsoc_i/accel_role_$i/inst]
  set role_name position_role
  read_checkpoint -cell [get_cells mpsoc_i/accel_role_$i/inst] ${dcp_dir}/${role_name}.dcp
  incr i 1
}

# Design optimization
opt_design

# Save debug probe file
write_debug_probes -force ${out_dir}/debug_nets.ltx

