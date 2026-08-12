module ecc_memory_controller #(
    parameter ADDR_WIDTH = 4,
    parameter DEPTH = 16
)(
    input  logic                  clk,
    input  logic                  rst,

    input  logic                  write_en,
    input  logic                  read_en,

    input  logic [ADDR_WIDTH-1:0] addr,
    input  logic [63:0]           data_in,

    output logic [63:0]           data_out,
    output logic                  data_valid,

    output logic                  single_error,
    output logic                  double_error
);

    // 72-bit memory
    logic [71:0] memory [0:DEPTH-1];

    logic [71:0] encoded_data;

    logic [63:0] decoded_data;
    logic        decoder_single_error;
    logic        decoder_double_error;

    // ECC Encoder
    ecc_encoder encoder (
        .data_in(data_in),
        .codeword(encoded_data)
    );

    // ECC Decoder
    ecc_decoder decoder (
        .codeword_in(memory[addr]),

        .data_out(decoded_data),
        .single_error(decoder_single_error),
        .double_error(decoder_double_error)
    );

    // Controller
    always_ff @(posedge clk) begin

        if (rst) begin

            data_out     <= 64'b0;
            data_valid   <= 1'b0;
            single_error <= 1'b0;
            double_error <= 1'b0;

        end
        else begin

            data_valid   <= 1'b0;
            single_error <= 1'b0;
            double_error <= 1'b0;

            // Write operation
            if (write_en) begin
                memory[addr] <= encoded_data;
            end

            // Read operation
            if (read_en) begin

                data_out     <= decoded_data;
                data_valid   <= 1'b1;

                single_error <= decoder_single_error;
                double_error <= decoder_double_error;

            end

        end

    end

endmodule