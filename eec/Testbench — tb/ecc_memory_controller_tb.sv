`timescale 1ns/1ps

module ecc_memory_controller_tb;

    logic clk;
    logic rst;

    logic write_en;
    logic read_en;

    logic [3:0]  addr;
    logic [63:0] data_in;

    logic [63:0] data_out;
    logic        data_valid;

    logic single_error;
    logic double_error;

    // Device Under Test
    ecc_memory_controller #(
        .ADDR_WIDTH(4),
        .DEPTH(16)
    ) dut (

        .clk(clk),
        .rst(rst),

        .write_en(write_en),
        .read_en(read_en),

        .addr(addr),
        .data_in(data_in),

        .data_out(data_out),
        .data_valid(data_valid),

        .single_error(single_error),
        .double_error(double_error)
    );


    // Clock
    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


    // Test sequence
    initial begin

        $display("");
        $display("==========================================");
        $display("     ECC MEMORY CONTROLLER TEST");
        $display("==========================================");


        // Initial values
        rst      = 1'b1;
        write_en = 1'b0;
        read_en  = 1'b0;
        addr     = 4'b0;
        data_in  = 64'b0;

        #20;

        rst = 1'b0;


        // ==================================================
        // TEST 1 : NORMAL WRITE
        // ==================================================

        $display("");
        $display("TEST 1: NORMAL WRITE");

        @(negedge clk);

        addr     = 4'h5;
        data_in  = 64'h1234_5678_ABCD_EF00;
        write_en = 1'b1;

        @(negedge clk);

        write_en = 1'b0;

        $display("Address : %h", addr);
        $display("Data    : %h", data_in);
        $display("STATUS  : WRITE COMPLETE");


        // ==================================================
        // TEST 2 : NORMAL READ
        // ==================================================

        $display("");
        $display("TEST 2: NORMAL READ");

        @(negedge clk);

        addr    = 4'h5;
        read_en = 1'b1;

        @(negedge clk);

        read_en = 1'b0;

        #1;

        $display("Read Data : %h", data_out);

        if (data_out == 64'h1234_5678_ABCD_EF00) begin
            $display("RESULT : PASS");
        end
        else begin
            $display("RESULT : FAIL");
        end


        // ==================================================
        // TEST 3 : SINGLE BIT ERROR
        // ==================================================

        $display("");
        $display("TEST 3: SINGLE BIT ERROR");

        // Inject one bit error
        dut.memory[4'h5][10] =
            ~dut.memory[4'h5][10];

        $display("Injected single-bit error");

        @(negedge clk);

        addr    = 4'h5;
        read_en = 1'b1;

        @(negedge clk);

        read_en = 1'b0;

        #1;

        $display("Corrected Data : %h", data_out);
        $display("Single Error   : %b", single_error);
        $display("Double Error   : %b", double_error);

        if ((data_out == 64'h1234_5678_ABCD_EF00) &&
            (single_error == 1'b1) &&
            (double_error == 1'b0)) begin

            $display("RESULT : PASS - SINGLE BIT CORRECTED");

        end
        else begin

            $display("RESULT : FAIL");

        end


        // ==================================================
        // TEST 4 : DOUBLE BIT ERROR
        // ==================================================

        $display("");
        $display("TEST 4: DOUBLE BIT ERROR");

        // Inject two errors
        dut.memory[4'h5][15] =
            ~dut.memory[4'h5][15];

        dut.memory[4'h5][25] =
            ~dut.memory[4'h5][25];

        $display("Injected double-bit error");

        @(negedge clk);

        addr    = 4'h5;
        read_en = 1'b1;

        @(negedge clk);

        read_en = 1'b0;

        #1;

        $display("Data          : %h", data_out);
        $display("Single Error  : %b", single_error);
        $display("Double Error  : %b", double_error);

        if (double_error == 1'b1) begin

            $display("RESULT : PASS - DOUBLE BIT DETECTED");

        end
        else begin

            $display("RESULT : FAIL");

        end


        // ==================================================
        // END
        // ==================================================

        $display("");
        $display("==========================================");
        $display("       SIMULATION COMPLETED");
        $display("==========================================");

        #20;

        $finish;

    end

endmodules