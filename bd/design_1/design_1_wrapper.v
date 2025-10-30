`timescale 1 ps / 1 ps
//================================================================================
// Block Design Wrapper: design_1_wrapper
//
// Top-level wrapper for Gaussian Filter video processing system
//================================================================================

module design_1_wrapper (
    // Clock and Reset
    input wire clk_100MHz,
    input wire reset_n,
    
    // Video Input Stream
    input wire [7:0] pixel_in_0,
    input wire pixel_valid_0,
    input wire sof_0,
    input wire eol_0,
    
    // Video Output Stream
    output wire [7:0] pixel_out_0,
    output wire pixel_valid_out_0,
    output wire sof_out_0,
    output wire eol_out_0
);

//================================================================================
// Internal Wire Definitions
//================================================================================

wire [7:0] pixel_in_0_1;
wire pixel_valid_0_1;
wire sof_0_1;
wire eol_0_1;
wire [7:0] pixel_out_0_1;
wire pixel_valid_out_0_1;
wire sof_out_0_1;
wire eol_out_0_1;

//================================================================================
// Signal Assignments
//================================================================================

assign pixel_in_0_1 = pixel_in_0;
assign pixel_valid_0_1 = pixel_valid_0;
assign sof_0_1 = sof_0;
assign eol_0_1 = eol_0;
assign pixel_out_0 = pixel_out_0_1;
assign pixel_valid_out_0 = pixel_valid_out_0_1;
assign sof_out_0 = sof_out_0_1;
assign eol_out_0 = eol_out_0_1;

//================================================================================
// Block Design Instance
//================================================================================

design_1 design_1_i (
    .clk_100MHz(clk_100MHz),
    .eol_0(eol_0_1),
    .eol_out_0(eol_out_0_1),
    .pixel_in_0(pixel_in_0_1),
    .pixel_out_0(pixel_out_0_1),
    .pixel_valid_0(pixel_valid_0_1),
    .pixel_valid_out_0(pixel_valid_out_0_1),
    .reset_n(reset_n),
    .sof_0(sof_0_1),
    .sof_out_0(sof_out_0_1)
);

endmodule
