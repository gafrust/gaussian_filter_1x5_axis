#!/bin/bash
#================================================================================
# Gaussian Filter Project Manager
#
# Usage: ./project_manager.sh <command> [options]
#================================================================================

PROJECT_NAME="gaussian_filter_1x5_axis"
VIVADO_CMD="vivado -mode batch"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored message
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Help function
show_help() {
    echo "Gaussian Filter 1x5 Project Manager"
    echo ""
    echo "Usage: $0 <command>"
    echo ""
    echo "Commands:"
    echo "  create_ip    - Create Gaussian Filter IP core"
    echo "  sim_ip       - Simulate IP core"
    echo "  sim_bd       - Simulate Block Design"
    echo "  build        - Build complete project"
    echo "  clean        - Clean project files"
    echo "  help         - Show this help"
    echo ""
}

# Check if Vivado is available
check_vivado() {
    if ! command -v vivado &> /dev/null; then
        print_error "Vivado not found in PATH"
        exit 1
    fi
}

# Create IP core
create_ip() {
    print_info "Creating Gaussian Filter IP core..."
    $VIVADO_CMD -source scripts/create_ip.tcl -log ip_creation.log
    if [ $? -eq 0 ]; then
        print_info "IP core created successfully"
    else
        print_error "IP creation failed"
        exit 1
    fi
}

# Simulate IP core
sim_ip() {
    print_info "Simulating IP core..."
    $VIVADO_CMD -source scripts/simulate_project.tcl -tclargs "gaussian_filter_1x5_tb" -log ip_simulation.log
    if [ $? -eq 0 ]; then
        print_info "IP simulation completed"
    else
        print_error "IP simulation failed"
        exit 1
    fi
}

# Simulate Block Design
sim_bd() {
    print_info "Simulating Block Design..."
    $VIVADO_CMD -source scripts/simulate_project.tcl -tclargs "design_1_tb" -log bd_simulation.log
    if [ $? -eq 0 ]; then
        print_info "Block Design simulation completed"
    else
        print_error "Block Design simulation failed"
        exit 1
    fi
}

# Build project
build_project() {
    print_info "Building project: $PROJECT_NAME"
    $VIVADO_CMD -source scripts/build_project.tcl -tclargs "$PROJECT_NAME" -log project_build.log
    if [ $? -eq 0 ]; then
        print_info "Project build completed successfully"
    else
        print_error "Project build failed"
        exit 1
    fi
}

# Clean project
clean_project() {
    print_warn "Cleaning project files..."
    $VIVADO_CMD -source scripts/clean_project.tcl -tclargs "$PROJECT_NAME" -log project_clean.log
    print_info "Project cleanup completed"
}

# Main command handler
case "$1" in
    "create_ip")
        check_vivado
        create_ip
        ;;
    "sim_ip")
        check_vivado
        sim_ip
        ;;
    "sim_bd")
        check_vivado
        sim_bd
        ;;
    "build")
        check_vivado
        build_project
        ;;
    "clean")
        check_vivado
        clean_project
        ;;
    "help"|"-h"|"--help")
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
