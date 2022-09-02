
open_checkpoint ${dcp_dir}/route.dcp

set shell_dcp_loc ${script_dir}/../shell/${board}/dcp

exec mkdir -p ${shell_dcp_loc}

# Write abstract shell for each ROLE
set i 0
while {$i < ${role_num}} {
  write_abstract_shell -cell [get_cells mpsoc_i/accel_role_$i/inst] -force \
      ${shell_dcp_loc}/shell_region_$i.dcp

  incr i 1
}

