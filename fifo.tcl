create_bd_cell -type ip -vlnv xilinx.com:ip:fifo_generator:13.2 fifo_generator_0
set_property -dict [list CONFIG.Input_Data_Width {16} CONFIG.Output_Data_Width {16}] [get_bd_cells fifo_generator_0]
