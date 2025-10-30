#================================================================================
# Build Script for Gaussian Filter 1x5 Project
#
# Usage: vivado -mode batch -source build_project.tcl -tclargs <project_name>
#================================================================================

# Command line arguments
set project_name [lindex $argv 0]
set part "xc7z020clg400-1"

if {$project_name == ""} {
    set project_name "gaussian_filter_1x5_axis"
}

puts "========================================="
puts " Building Project: $project_name"
puts " Target Part: $part"
puts "========================================="

# Create project
create_project $project_name ./$project_name -part $part

# Set project properties
set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]
set_property source_mgmt_mode DisplayOnly [current_project]

# Add IP repository
set_property ip_repo_paths ./ip [current_project]
update_ip_catalog

# Add source files
# Block Design
source ./bd/design_1/create_design_1.tcl

# Generate Block Design output products
generate_target all [get_files ./$project_name.srcs/sources_1/bd/design_1/design_1.bd]
make_wrapper -files [get_files ./$project_name.srcs/sources_1/bd/design_1/design_1.bd] -top
add_files -norecurse ./$project_name.srcs/sources_1/bd/design_1/hdl/design_1_wrapper.v

# Add constraints if they exist
if {[file exists "./src/constraints/timing.xdc"]} {
    add_files -fileset constrs_1 ./src/constraints/timing.xdc
}

# Update compile order
update_compile_order -fileset sources_1

puts "✅ Project setup completed"
puts "========================================="

# Run synthesis
puts "Starting synthesis..."
launch_runs synth_1 -jobs 4
wait_on_run synth_1

set synth_status [get_property STATUS [get_runs synth_1]]
if {$synth_status != "synth_design Complete"} {
    puts "❌ Synthesis failed with status: $synth_status"
    return 1
}
puts "✅ Synthesis completed successfully"

# Run implementation
puts "Starting implementation..."
launch_runs impl_1 -jobs 4
wait_on_run impl_1

set impl_status [get_property STATUS [get_runs impl_1]]
if {$impl_status != "impl_design Complete"} {
    puts "❌ Implementation failed with status: $impl_status"
    return 1
}
puts "✅ Implementation completed successfully"

# Generate bitstream
puts "Generating bitstream..."
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

set bitstream_status [get_property STATUS [get_runs impl_1]]
if {$bitstream_status != "write_bitstream Complete"} {
    puts "❌ Bitstream generation failed with status: $bitstream_status"
    return 1
}
puts "✅ Bitstream generated successfully"

# Reports
report_timing_summary -file ./$project_name/reports/timing_summary.rpt
report_utilization -file ./$project_name/reports/utilization.rpt
report_power -file ./$project_name/reports/power_analysis.rpt

puts "========================================="
puts " BUILD COMPLETED SUCCESSFULLY"
puts " Project: $project_name"
puts " Part: $part"
puts " Reports: ./$project_name/reports/"
puts " Bitstream: ./$project_name.runs/impl_1/"
puts "========================================="
