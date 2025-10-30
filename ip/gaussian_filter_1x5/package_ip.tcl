#================================================================================
# IP Packaging Script for Gaussian Filter 1x5
#
# Usage in Vivado TCL console:
# source package_ip.tcl
#================================================================================

# IP Configuration
set ip_name "gaussian_filter_1x5"
set ip_library "npo"
set ip_vendor "npo"
set ip_version "1.0"
set ip_display_name "Gaussian Filter 1x5"
set ip_description "5-tap Gaussian filter for video stream processing with border mirroring"

# Create temporary project for IP packaging
create_project -force $ip_name ./temp_$ip_name -part xc7z020clg400-1

# Add source files
add_files -norecurse ./gaussian_filter_1x5.v
update_compile_order -fileset sources_1

# Create IP definition
ipx::package_project -root_dir ./$ip_name -vendor $ip_vendor -library $ip_library -taxonomy /User_IP

# Set IP properties
set_property name $ip_display_name [ipx::current_core]
set_property version $ip_version [ipx::current_core]
set_property display_name $ip_display_name [ipx::current_core]
set_property description $ip_description [ipx::current_core]
set_property vendor_display_name "NPO" [ipx::current_core]
set_property company_url "http://www.npo.com" [ipx::current_core]

# Define bus interfaces
ipx::infer_bus_interfaces xilinx.com:signal:clock_rtl:1.0 [ipx::current_core]
ipx::infer_bus_interfaces xilinx.com:signal:reset_rtl:1.0 [ipx::current_core]

# Set clock and reset associations
ipx::add_bus_parameter ASSOCIATED_BUSIF [ipx::get_bus_interfaces clk -of_objects [ipx::current_core]]
ipx::add_bus_parameter ASSOCIATED_RESET [ipx::get_bus_interfaces clk -of_objects [ipx::current_core]]
set_property value reset_n [ipx::get_bus_parameters ASSOCIATED_RESET -of_objects [ipx::get_bus_interfaces clk -of_objects [ipx::current_core]]]

# Save IP core
ipx::save_core [ipx::current_core]

# Cleanup
close_project
file delete -force ./temp_$ip_name

puts "========================================="
puts "IP Core packaged successfully!"
puts "Name: $ip_display_name"
puts "Version: $ip_version"
puts "Location: ./$ip_name"
puts "========================================="
