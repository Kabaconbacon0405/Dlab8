`timescale 1ns / 1ns

module tb_top_module();

    reg sys_clk;
    reg sys_rst_n;
    wire LED_R;
    wire LED_G;
    wire LED_B;
    wire [7:0] AN;
    wire [6:0] seg;
    wire DP;

    // --- INSTANTIATE UUT WITH ACCELERATED PARAMETERS ---
    top_module #(
        .MAX_SEC(27'd49), // sec_tick fires every 50 clock cycles (500ns)
        .MAX_MUX(17'd4)   // mux_tick fires every 5 clock cycles (50ns)
    ) uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .LED_R(LED_R),
        .LED_G(LED_G),
        .LED_B(LED_B),
        .AN(AN),
        .seg(seg), 
        .DP(DP)
    );

    // 100MHz System Clock
    always #5 sys_clk = ~sys_clk;

    initial begin
        // 1. Initialize
        sys_clk = 0;
        sys_rst_n = 0;

        // 2. Release Reset
        #100 sys_rst_n = 1; 

        // 3. traffic light cycle
        // Because a "second" is 500ns, the Red light (10 seconds) will take 5,000ns.
        // run for 15,000ns to see Red, Yellow, and Green.
        #15_000;

        $finish;
    end

endmodule