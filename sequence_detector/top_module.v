module top_module #(
    //2 Hz (0.5 seconds per bit)
    // 100MHz clock * 0.5 seconds = 50,000,000 cycles
    parameter BAUD_MAX = 27'd49_999_999 
)(
    input  sys_clk,
    input  sys_rst_n,
    input  seq_in,      // The raw Pmod input pin
    output [7:0] LED,   // The 8 yellow LEDs
    output RGB_R,       // Sequence detected!
    output RGB_G,       // Looking for sequence...
    output RGB_B        // Always off
);

    // --- INTERNAL WIRES ---
    reg  [26:0] baud_cnt;
    reg  sample_tick;
    
    wire [7:0] history_bus;
    wire detected_flag;


    // --- 1. THE BAUD RATE TIMER ---
    
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            baud_cnt    <= 27'd0;
            sample_tick <= 1'b0;
        end else begin
            if (baud_cnt == BAUD_MAX) begin
                baud_cnt <= 27'd0;
                sample_tick <= 1'd1;
            end else begin
                baud_cnt <= baud_cnt + 27'd1;
                sample_tick <= 1'd0;
            end
        end
    end


    // --- 2. THE SAMPLER INSTANTIATION ---
    data_sampler u_sampler (
        .clk(sys_clk),
        .rst_n(sys_rst_n),
        .sample_tick(sample_tick),
        .in_bit(seq_in),
        .history(history_bus)
    );

    assign LED = history_bus;


    // --- 3. THE DETECTOR INSTANTIATION ---
    seq_detector u_detector (
        .history(history_bus),
        .detected(detected_flag)
    );


    // --- 4.  THE RGB LOGIC ---
    assign RGB_R = (detected_flag) ? 1'd1 : 1'd0;
    assign RGB_G = (detected_flag) ? 1'd0 : 1'd1;
    assign RGB_B = 1'd0;

endmodule