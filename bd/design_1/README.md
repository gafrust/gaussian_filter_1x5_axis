# Block Design: design_1

Complete video processing system with Gaussian Filter 1x5 IP core.

## Architecture


## Interfaces

### Inputs
- `clk_100MHz` - 100 MHz system clock
- `reset_n` - Active low reset
- `pixel_in_0[7:0]` - Input pixel data
- `pixel_valid_0` - Input data valid
- `sof_0` - Start of Frame
- `eol_0` - End of Line

### Outputs
- `pixel_out_0[7:0]` - Filtered pixel data
- `pixel_valid_out_0` - Output data valid
- `sof_out_0` - Delayed Start of Frame
- `eol_out_0` - Delayed End of Line

## Pipeline Characteristics

- **Total Delay**: 2 clock cycles
- **Throughput**: 1 pixel per cycle
- **Border Handling**: Mirroring
- **Arithmetic**: Fixed-point Q2.14

## Usage

1. Add IP core to Vivado repository
2. Run TCL script: `source create_design_1.tcl`
3. Generate output products
4. Use wrapper in top-level design

## Testbench

The included testbench verifies:
- Reset sequence
- Complete frame processing
- Border condition handling
- Control signal propagation
