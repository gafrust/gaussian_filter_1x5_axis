#================================================================================
# IP Creation Script for Gaussian Filter
#
# Usage: vivado -mode batch -source create_ip.tcl
#================================================================================

puts "========================================="
puts " Creating Gaussian Filter 1x5 IP Core"
puts "========================================="

# Source the IP packaging script
if {[file exists "./ip/gaussian_filter_1x5/package_ip.tcl"]} {
    source ./ip/gaussian_filter_1x5/package_ip.tcl
    puts "✅ IP core created successfully"
} else {
    puts "❌ IP packaging script not found"
    puts "Expected: ./ip/gaussian_filter_1x5/package_ip.tcl"
}

puts "========================================="
