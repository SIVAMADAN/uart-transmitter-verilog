`timescale 1ns/1ps

module tb_uart_tx;

    localparam integer CLK_PERIOD_NS = 20;
    localparam integer CLKS_PER_BIT  = 5208;
    localparam integer BIT_PERIOD_NS = CLKS_PER_BIT * CLK_PERIOD_NS;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    integer error_count;
    integer bit_number;

    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    initial clk = 1'b0;
    always #(CLK_PERIOD_NS/2) clk = ~clk;

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);
    end

    // Drive one byte and sample the transmitted frame from the known
    // start-request acceptance edge, rather than waiting for a TX edge
    // that may already have occurred.
    task send_and_check_byte;
        input [7:0] data_to_send;
        integer bit_index;
        begin
            @(negedge clk);
            tx_data  = data_to_send;
            tx_start = 1'b1;

            // DUT accepts tx_start on this rising edge.
            @(posedge clk);
            #1;
            tx_start = 1'b0;

            // Sample the middle of the start bit.
            #(BIT_PERIOD_NS/2);
            if (tx !== 1'b0) begin
                $display("ERROR: Start bit mismatch for 0x%02h. Expected 0, got %b",
                         data_to_send, tx);
                error_count = error_count + 1;
            end

            // Sample each data bit at its center, LSB first.
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                #(BIT_PERIOD_NS);
                if (tx !== data_to_send[bit_index]) begin
                    $display("ERROR: Byte 0x%02h, data bit %0d mismatch. Expected %b, got %b",
                             data_to_send, bit_index,
                             data_to_send[bit_index], tx);
                    error_count = error_count + 1;
                end
            end

            // Sample the middle of the stop bit.
            #(BIT_PERIOD_NS);
            if (tx !== 1'b1) begin
                $display("ERROR: Stop bit mismatch for 0x%02h. Expected 1, got %b",
                         data_to_send, tx);
                error_count = error_count + 1;
            end

            // tx_done should pulse at the end of the stop bit.
            wait (tx_done === 1'b1);
            @(negedge clk);
            if (tx_busy !== 1'b0) begin
                $display("ERROR: tx_busy did not return low after byte 0x%02h",
                         data_to_send);
                error_count = error_count + 1;
            end

            if (error_count == 0)
                $display("PASS: Byte 0x%02h transmitted correctly.", data_to_send);
            else
                $display("Checked byte 0x%02h; cumulative errors = %0d",
                         data_to_send, error_count);
        end
    endtask

    initial begin
        rst = 1'b1;
        tx_start = 1'b0;
        tx_data = 8'h00;
        error_count = 0;

        repeat (5) @(negedge clk);
        rst = 1'b0;
        repeat (2) @(negedge clk);

        send_and_check_byte(8'hA5);
        send_and_check_byte(8'h3C);
        send_and_check_byte(8'h00);

        if (error_count == 0)
            $display("PASS: All UART transmitter tests completed successfully.");
        else
            $display("FAIL: UART transmitter test completed with %0d error(s).",
                     error_count);

        $finish;
    end

    initial begin
        #20000000;
        $display("FATAL: Testbench timeout.");
        $finish;
    end

endmodule
