`timescale 1ns / 1ns

module tb_top_module();

    reg sys_clk;
    reg sys_rst_n;
    wire LED_R;
    wire LED_G;
    wire LED_B;

    // --- INSTANTIATE THE UUT WITH SYNCHRONIZED OVERRIDE ---
    top_module #(
        // 99,999 cycles = 1 millisecond. 
        // This exactly matches the speed of one full PWM cycle!
        .FADE_MAX(20'd99_999) 
    ) uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .LED_R(LED_R),
        .LED_G(LED_G),
        .LED_B(LED_B)
    );

    // 100MHz System Clock
    always #5 sys_clk = ~sys_clk;

    initial begin
        // 1. Initialize
        sys_clk = 0;
        sys_rst_n = 0;

        // Release reset
        #100 sys_rst_n = 1; 
        
        // 2. Run Light Show Red -> Green -> Blue
        #150_000_000;

        $finish;
    end

endmodule