#================================================================================
# Project Cleanup Script
#
# Removes generated files and directories
#================================================================================

set project_name [lindex $argv 0]

if {$project_name == ""} {
    set project_name "gaussian_filter_1x5_axis"
}

puts "========================================="
puts " Cleaning Project: $project_name"
puts "========================================="

# List of directories and files to remove
set cleanup_items {
    "$project_name"
    "*.jou"
    "*.log"
    "*.str"
    "*.cache"
    "*.hw"
    "*.sim"
    "*.ip_user_files"
    "*.xpr"
    "*.xml"
    "*.html"
    "*.txt"
}

foreach item $cleanup_items {
    if {[file exists $item]} {
        if {[file isdirectory $item]} {
            file delete -force $item
            puts "Removed directory: $item"
        } else {
            foreach file [glob -nocomplain $item] {
                file delete $file
                puts "Removed file: $file"
            }
        }
    }
}

puts "✅ Project cleanup completed"
puts "========================================="
