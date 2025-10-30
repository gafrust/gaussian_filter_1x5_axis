#================================================================================
# Block Design Creation Script for design_1
#
# Creates complete video processing pipeline with Gaussian Filter
#================================================================================

# Create new Block Design
create_bd_design "design_1"
update_compile_order -fileset sources_1

# Create interface ports
# Clock and Reset
create_bd_port -dir I -type clk clk_100MHz
create_bd_port -dir I -type rst reset_n

# Video Input Interface
create_bd_port -dir I -type data pixel_in_0
set_property CONFIG.DATA_WIDTH {8} [get_bd_ports pixel_in_0]

create_bd_port -dir I pixel_valid_0
create_bd_port -dir I sof_0  
create_bd_port -dir I eol_0

# Video Output Interface
create_bd_port -dir O -type data pixel_out_0
set_property CONFIG.DATA_WIDTH {8} [get_bd_ports pixel_out_0]

create_bd_port -dir O pixel_valid_out_0
create_bd_port -dir O sof_out_0
create_bd_port -dir O eol_out_0

# Create constant for enable signal
create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
set_property CONFIG.CONST_VAL {1} [get_bd_cells xlconstant_0]

# Create processor system reset for proper reset handling
create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 proc_sys_reset_0

# Add Gaussian Filter IP
create_bd_cell -type ip -vlnv npo:user:gaussian_filter_1x5:1.0 gaussian_filter_1x5_0

# Clock connections
connect_bd_net [get_bd_ports clk_100MHz] [get_bd_pins proc_sys_reset_0/slowest_sync_clk]
connect_bd_net [get_bd_ports clk_100MHz] [get_bd_pins gaussian_filter_1x5_0/clk]

# Reset connections  
connect_bd_net [get_bd_ports clk_100MHz] [get_bd_pins proc_sys_reset_0/ext_reset_in]
connect_bd_net [get_bd_ports reset_n] [get_bd_pins proc_sys_reset_0/aux_reset_in]
connect_bd_net [get_bd_pins proc_sys_reset_0/peripheral_aresetn] [get_bd_pins gaussian_filter_1x5_0/reset_n]

# Enable connection
connect_bd_net [get_bd_pins xlconstant_0/dout] [get_bd_pins gaussian_filter_1x5_0/en]

# Video input connections
connect_bd_net [get_bd_ports pixel_in_0] [get_bd_pins gaussian_filter_1x5_0/pixel_in]
connect_bd_net [get_bd_ports pixel_valid_0] [get_bd_pins gaussian_filter_1x5_0/pixel_valid]
connect_bd_net [get_bd_ports sof_0] [get_bd_pins gaussian_filter_1x5_0/sof]
connect_bd_net [get_bd_ports eol_0] [get_bd_pins gaussian_filter_1x5_0/eol]

# Video output connections
connect_bd_net [get_bd_pins gaussian_filter_1x5_0/pixel_out] [get_bd_ports pixel_out_0]
connect_bd_net [get_bd_pins gaussian_filter_1x5_0/pixel_valid_out] [get_bd_ports pixel_valid_out_0]
connect_bd_net [get_bd_pins gaussian_filter_1x5_0/sof_out] [get_bd_ports sof_out_0]
connect_bd_net [get_bd_pins gaussian_filter_1x5_0/eol_out] [get_bd_ports eol_out_0]

# Create address segments (required for BD validation)

# Validate and save BD
validate_bd_design
save_bd_design

puts "========================================="
puts "Block Design 'design_1' created successfully!"
puts "========================================="
puts "Components:"
puts "  - Gaussian Filter 1x5 IP"
puts "  - Processor System Reset"
puts "  - Constant (enable)"
puts "========================================="
puts "Interfaces:"
puts "  Input:  pixel_in, pixel_valid, sof, eol"
puts "  Output: pixel_out, pixel_valid_out, sof_out, eol_out"
puts "========================================="
