`timescale 1ns/1ns
module uart_tx_tb;
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, uart_tx_tb);
end
  
    reg        clk = 0, rst = 1, start = 0;
    reg  [7:0] data = 0;
    wire       tx, busy;
    integer    errors = 0, n;

    uart_tx #(.CLKS_PER_BIT(8)) dut (.clk(clk), .rst(rst), .start(start),
                                     .data(data), .tx(tx), .busy(busy));

    always #5 clk = ~clk;

    task check(input expected, input [7:0] value);
        begin
            if (tx !== expected || busy !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 5)
                    $display("FAIL byte=%h at %0t ns: tx=%b expected=%b busy=%b",
                             value, $time, tx, expected, busy);
            end
        end
    endtask

    // Send one byte and sample the middle of every bit, like a receiver
    task send(input [7:0] value);
        integer i;
        begin
            @(negedge clk); data = value; start = 1;
            @(negedge clk); data = ~value; start = 0;  // input changes
            repeat (4) @(negedge clk);                 // middle of start bit
            check(1'b0, value);
            for (i = 0; i < 8; i = i + 1) begin
                start = (i == 3);                      // must be ignored
                repeat (8) @(negedge clk);
                check(value[i], value);
            end
            repeat (8) @(negedge clk);                 // stop bit
            check(1'b1, value);
            repeat (8) @(negedge clk);                 // back to idle
            if (tx !== 1'b1 || busy !== 1'b0) errors = errors + 1;
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        for (n = 0; n < 256; n = n + 1) send(n);       // every possible byte
        if (errors == 0) $display("PASS: all 256 bytes sent correctly");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
