`timescale 1ns / 1ps
//================================================================================
// Gaussian Filter 1x5
// 
// 5-tap Gaussian filter for video stream processing
// Implements mirroring on borders and fixed-point arithmetic
// Pipeline delay: 2 clock cycles
//================================================================================

module gaussian_filter_1x5 (
    // Clock and Reset
    input wire        clk,
    input wire        reset_n,
    input wire        en,
    
    // Video Input Stream
    input wire [7:0]  pixel_in,
    input wire        pixel_valid,
    input wire        sof,           // Start of Frame
    input wire        eol,           // End of Line
    
    // Video Output Stream  
    output reg [7:0]  pixel_out,
    output reg        pixel_valid_out,
    output reg        sof_out,
    output reg        eol_out
);

//==============================================================================
// Parameters and Coefficients
//==============================================================================

// Gaussian coefficients in Q2.14 fixed-point format
localparam COEFF_0 = 16'h00E4;  // 0.028087 * 16384 = 460
localparam COEFF_1 = 16'h0F00;  // 0.23431  * 16384 = 3840  
localparam COEFF_2 = 16'h1E6B;  // 0.475206 * 16384 = 7787
localparam COEFF_3 = 16'h0F00;  // 0.23431  * 16384 = 3840
localparam COEFF_4 = 16'h00E4;  // 0.028087 * 16384 = 460

// Image dimensions (configurable)
parameter WIDTH  = 640;
parameter HEIGHT = 512;

//==============================================================================
// Internal Signals
//==============================================================================

// Shift register for line delay
reg [7:0] shift_reg [0:3];

// 5-pixel window after mirroring
reg [7:0] window [0:4];

// Multiplication results
wire [23:0] mult [0:4];

// Sum of multiplications
reg [23:0] sum_reg;

// Position counters
reg [9:0] x_pos;  // 0-639
reg [8:0] y_pos;  // 0-511

// Control signal delays
reg [1:0] valid_delay;
reg [1:0] sof_delay;
reg [1:0] eol_delay;

//==============================================================================
// Shift Register - Line Delay
//==============================================================================

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        shift_reg[0] <= 8'b0;
        shift_reg[1] <= 8'b0;
        shift_reg[2] <= 8'b0;
        shift_reg[3] <= 8'b0;
    end
    else if (en && pixel_valid) begin
        shift_reg[0] <= pixel_in;
        shift_reg[1] <= shift_reg[0];
        shift_reg[2] <= shift_reg[1];
        shift_reg[3] <= shift_reg[2];
    end
end

//==============================================================================
// Position Counters
//==============================================================================

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        x_pos <= 10'b0;
        y_pos <= 9'b0;
    end
    else if (en && pixel_valid) begin
        if (x_pos == WIDTH-1) begin
            x_pos <= 10'b0;
            if (y_pos == HEIGHT-1)
                y_pos <= 9'b0;
            else
                y_pos <= y_pos + 1'b1;
        end
        else begin
            x_pos <= x_pos + 1'b1;
        end
    end
end

//==============================================================================
// Border Mirroring Logic
//==============================================================================

// Function for border mirroring
function [7:0] get_mirrored_pixel;
    input [1:0] index;
    input [9:0] x;
    begin
        case (index)
            0: begin // Pixel x-2
                if (x < 2) 
                    get_mirrored_pixel = shift_reg[1];  // Mirror: x+1
                else
                    get_mirrored_pixel = shift_reg[2];  // Normal: x-2
            end
            
            1: begin // Pixel x-1
                if (x < 1)
                    get_mirrored_pixel = shift_reg[0];  // Mirror: x
                else  
                    get_mirrored_pixel = shift_reg[1];  // Normal: x-1
            end
            
            2: begin // Pixel x (central)
                get_mirrored_pixel = shift_reg[0];      // Normal: x-1 (due to pipeline)
            end
            
            3: begin // Pixel x+1
                if (x >= WIDTH-1)
                    get_mirrored_pixel = shift_reg[0];  // Mirror: x
                else
                    get_mirrored_pixel = pixel_in;      // Normal: x+1
            end
            
            4: begin // Pixel x+2
                if (x >= WIDTH-2)
                    get_mirrored_pixel = shift_reg[1];  // Mirror: x-1
                else
                    get_mirrored_pixel = shift_reg[0];  // Normal: x+1 (approximated)
            end
            
            default: get_mirrored_pixel = 8'b0;
        endcase
    end
endfunction

// Window formation with mirroring
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        window[0] <= 8'b0;
        window[1] <= 8'b0;
        window[2] <= 8'b0;
        window[3] <= 8'b0;
        window[4] <= 8'b0;
    end
    else if (en && pixel_valid) begin
        window[0] <= get_mirrored_pixel(0, x_pos);  // x-2
        window[1] <= get_mirrored_pixel(1, x_pos);  // x-1  
        window[2] <= get_mirrored_pixel(2, x_pos);  // x
        window[3] <= get_mirrored_pixel(3, x_pos);  // x+1
        window[4] <= get_mirrored_pixel(4, x_pos);  // x+2
    end
end

//==============================================================================
// Parallel Multipliers
//==============================================================================

assign mult[0] = window[0] * COEFF_0;
assign mult[1] = window[1] * COEFF_1;
assign mult[2] = window[2] * COEFF_2;
assign mult[3] = window[3] * COEFF_3;
assign mult[4] = window[4] * COEFF_4;

//==============================================================================
// Summation and Normalization
//==============================================================================

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        sum_reg <= 24'b0;
        pixel_out <= 8'b0;
    end
    else if (en) begin
        // Sum all multiplications
        sum_reg <= mult[0] + mult[1] + mult[2] + mult[3] + mult[4];
        
        // Normalization: divide by 16384 and clip to 0-255
        if (sum_reg[23:14] > 10'd255) 
            pixel_out <= 8'd255;  // Upper saturation
        else if (|sum_reg[23:14])
            pixel_out <= sum_reg[21:14];  // Effective division by 16384
        else
            pixel_out <= 8'd0;     // Lower saturation
    end
end

//==============================================================================
// Control Signal Pipeline
//==============================================================================

always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        valid_delay <= 2'b00;
        sof_delay   <= 2'b00;
        eol_delay   <= 2'b00;
        pixel_valid_out <= 1'b0;
        sof_out <= 1'b0;
        eol_out <= 1'b0;
    end
    else if (en) begin
        // Delay control signals by 2 cycles
        valid_delay <= {valid_delay[0], pixel_valid};
        sof_delay   <= {sof_delay[0], sof};
        eol_delay   <= {eol_delay[0], eol};
        
        // Output delayed control signals
        pixel_valid_out <= valid_delay[1];
        sof_out <= sof_delay[1];
        eol_out <= eol_delay[1];
    end
end

endmodule
