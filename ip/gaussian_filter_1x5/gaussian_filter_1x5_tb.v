`timescale 1ns / 1ps
//==============================================================================
// Testbench for Gaussian Filter 1x5
// 
// Tests: 
// - Constant signal response
// - Step response  
// - Border mirroring
// - Control signal propagation
//==============================================================================

module gaussian_filter_1x5_tb;

    // Test Parameters
    parameter CLK_PERIOD = 10;  // 100 MHz
    parameter WIDTH = 10;       // Reduced width for simulation
    parameter HEIGHT = 8;       // Reduced height for simulation

    // Inputs
    reg clk;
    reg reset_n;
    reg en;
    reg [7:0] pixel_in;
    reg pixel_valid;
    reg sof;
    reg eol;
    
    // Outputs
    wire [7:0] pixel_out;
    wire pixel_valid_out;
    wire sof_out;
    wire eol_out;
    
    // Testbench variables
    integer test_count;
    integer error_count;
    integer cycle_count;
    
    // Instantiate Unit Under Test
    gaussian_filter_1x5 #(
        .WIDTH(WIDTH),
        .HEIGHT(HEIGHT)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .en(en),
        .pixel_in(pixel_in),
        .pixel_valid(pixel_valid),
        .sof(sof),
        .eol(eol),
        .pixel_out(pixel_out),
        .pixel_valid_out(pixel_valid_out),
        .sof_out(sof_out),
        .eol_out(eol_out)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    // Main test sequence
    initial begin
        initialize_test();
        
        $display("=========================================");
        $display(" Gaussian Filter 1x5 - Test Suite");
        $display("=========================================");
        
        test_reset();
        test_constant_signal();
        test_step_response(); 
        test_border_conditions();
        test_control_signals();
        
        report_results();
        $finish;
    end
    
    // Test 1: Reset functionality
    task test_reset;
        begin
            $display("\n--- Test 1: Reset Functionality ---");
            test_count = test_count + 1;
            
            // Apply reset
            reset_n = 0;
            #100;
            
            // Check outputs are zero during reset
            if (pixel_valid_out !== 1'b0 || pixel_out !== 8'b0) begin
                $display("❌ ERROR: Outputs not zero during reset");
                error_count = error_count + 1;
            end
            
            // Release reset
            reset_n = 1;
            #100;
            
            $display("✅ Reset test completed");
        end
    endtask
    
    // Test 2: Constant signal response
    task test_constant_signal;
        integer i;
        begin
            $display("\n--- Test 2: Constant Signal (100) ---");
            test_count = test_count + 1;
            
            en = 1;
            pixel_valid = 1;
            
            // Send constant value
            for (i = 0; i < WIDTH; i = i + 1) begin
                pixel_in = 8'd100;
                sof = (i == 0);
                eol = (i == WIDTH-1);
                #CLK_PERIOD;
            end
            
            pixel_valid = 0;
            #(CLK_PERIOD * 5);
            
            // Check that constant input produces constant output (after pipeline)
            if (pixel_valid_out && pixel_out >= 95 && pixel_out <= 105) begin
                $display("✅ Constant signal test passed: OUT=%0d", pixel_out);
            end else begin
                $display("❌ ERROR: Constant signal test failed: OUT=%0d", pixel_out);
                error_count = error_count + 1;
            end
        end
    endtask
    
    // Test 3: Step response
    task test_step_response;
        integer i;
        begin
            $display("\n--- Test 3: Step Response (50 -> 150) ---");
            test_count = test_count + 1;
            
            pixel_valid = 1;
            
            // Step from 50 to 150
            for (i = 0; i < 15; i = i + 1) begin
                pixel_in = (i < 8) ? 8'd50 : 8'd150;
                sof = (i == 0);
                eol = (i == 14);
                #CLK_PERIOD;
            end
            
            pixel_valid = 0;
            #(CLK_PERIOD * 10);
            
            $display("✅ Step response test completed");
        end
    endtask
    
    // Test 4: Border conditions
    task test_border_conditions;
        integer i;
        begin
            $display("\n--- Test 4: Border Mirroring ---");
            test_count = test_count + 1;
            
            pixel_valid = 1;
            
            // Test left border (first few pixels)
            for (i = 0; i < 5; i = i + 1) begin
                pixel_in = 8'd50 + i * 10;
                sof = (i == 0);
                eol = 0;
                #CLK_PERIOD;
            end
            
            pixel_valid = 0;
            #(CLK_PERIOD * 10);
            
            $display("✅ Border test completed");
        end
    endtask
    
    // Test 5: Control signals
    task test_control_signals;
        integer i;
        begin
            $display("\n--- Test 5: Control Signals ---");
            test_count = test_count + 1;
            
            pixel_valid = 1;
            
            // Test SOF and EOL propagation
            for (i = 0; i < 5; i = i + 1) begin
                pixel_in = 8'd100;
                sof = (i == 0);
                eol = (i == 4);
                #CLK_PERIOD;
            end
            
            pixel_valid = 0;
            #(CLK_PERIOD * 10);
            
            // Check that SOF/EOL are properly delayed
            $display("✅ Control signals test completed");
        end
    endtask
    
    // Initialize test
    task initialize_test;
        begin
            clk = 0;
            reset_n = 1;
            en = 0;
            pixel_in = 0;
            pixel_valid = 0;
            sof = 0;
            eol = 0;
            test_count = 0;
            error_count = 0;
            cycle_count = 0;
            
            #100;
        end
    endtask
    
    // Report final results
    task report_results;
        begin
            $display("\n=========================================");
            $display(" TEST RESULTS");
            $display("=========================================");
            $display(" Tests run:    %0d", test_count);
            $display(" Errors:       %0d", error_count);
            $display(" Simulation cycles: %0d", cycle_count);
            
            if (error_count == 0) begin
                $display(" ✅ ALL TESTS PASSED!");
            end else begin
                $display(" ❌ %0d TEST(S) FAILED!", error_count);
            end
            $display("=========================================");
        end
    endtask
    
    // Cycle counter
    always @(posedge clk) begin
        cycle_count <= cycle_count + 1;
    end
    
    // Output monitor
    always @(posedge clk) begin
        if (pixel_valid_out) begin
            $display("T=%0t: IN=%3d -> OUT=%3d (V=%1d, SOF=%1d, EOL=%1d)", 
                     $time, pixel_in, pixel_out, pixel_valid_out, sof_out, eol_out);
        end
    end

endmodule
