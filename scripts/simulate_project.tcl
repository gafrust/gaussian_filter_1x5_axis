#================================================================================
# Simulation Script for Gaussian Filter 1x5 Project
#
# Usage: vivado -mode batch -source simulate_project.tcl -tclargs <testbench>
#================================================================================

set testbench_name [lindex $argv 0]

if {$testbench_name == ""} {
    set testbench_name "gaussian_filter_1x5_tb"
}

puts "========================================="
puts " Running Simulation: $testbench_name"
puts "========================================="

# Create simulation fileset if it doesn't exist
if {[get_filesets -quiet sim_1] == ""} {
    create_fileset -simset sim_1
}

# Add testbench files
# IP Core Testbench
if {[file exists "./ip/gaussian_filter_1x5/gaussian_filter_1x5_tb.v"]} {
    add_files -fileset sim_1 ./ip/gaussian_filter_1x5/gaussian_filter_1x5_tb.v
}

# Block Design Testbench  
if {[file exists "./bd/design_1/design_1_tb.v"]} {
    add_files -fileset sim_1 ./bd/design_1/design_1_tb.v
}

# Set top module for simulation
set_property top $testbench_name [get_filesets sim_1]
update_compile_order -fileset sim_1

# Launch simulation
launch_simulation -simset sim_1 -mode behavioral

puts "✅ Simulation launched successfully"
puts "Running simulation for 10us..."

# Run simulation
run 10us

puts "========================================="
puts " SIMULATION COMPLETED"
puts " Testbench: $testbench_name"
puts " Simulation time: 10us"
puts "========================================="

# Close simulation
close_sim
