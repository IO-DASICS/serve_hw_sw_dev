
open_checkpoint ${dcp_dir}/route.dcp

# Write abstract shell for each ROLE
set i 0
while {$i < ${role_num}} {
  write_abstract_shell -cell [get_cells mpsoc_i/accel_role_$i/inst] -force ${dcp_dir}/role_$i.dcp

  incr i 1
}

