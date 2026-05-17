`timescale 1ns / 1ns

module tb_top_module();

    reg sys_clk;
    reg sys_rst_n;
    reg seq_in;
    
    wire [7:0] LED;
    wire RGB_R;
    wire RGB_G;
    wire RGB_B;

    // --- INSTANTIATE UUT WITH ACCELERATED BAUD RATE ---
    // BAUD_MAX = 9 means the tick fires every 10 clock cycles (100ns)
    top_module #(
        .BAUD_MAX(27'd9) 
    ) uut (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .seq_in(seq_in),
        .LED(LED),
        .RGB_R(RGB_R),
        .RGB_G(RGB_G),
        .RGB_B(RGB_B)
    );

    // 100MHz System Clock
    always #5 sys_clk = ~sys_clk;

    // --- AD2 PATTERN GENERATOR SIMULATOR ---
    // This task holds a bit on the wire for exactly 100ns 
    // to match the accelerated baud rate of the FPGA.
    task send_bit(input b);
    begin
        seq_in = b;
        #100; 
    end
    endtask

    initial begin
        // 1. Initialize
        sys_clk = 0;
        sys_rst_n = 0;
        seq_in = 0;

        // 2. Release Reset
        #100 sys_rst_n = 1;

        // 3. Send some random garbage noise first
        send_bit(0);
        send_bit(1);
        send_bit(1);

        // 4. SEND THE TARGET SEQUENCE: 10101101
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(1);
        send_bit(0);
        send_bit(1); // <--- AT THIS EXACT MOMENT, RGB_R SHOULD FIRE!

        // 5. Send one more bit to break the sequence and turn the light green again
        send_bit(0);
        send_bit(0);

        #200;
        $finish;
    end

endmodule