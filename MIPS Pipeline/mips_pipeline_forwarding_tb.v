`timescale 1ns / 1ps

module mips_pipeline_forwarding_tb;

    // Inputs
    reg clk;
    reg rst;

    // Instantiate the forwarding-enabled MIPS pipeline
    mips_pipeline_forwarding uut (
        .clk(clk),
        .rst(rst)
    );

    // Clock generation (10 ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        rst = 1;

        // Reset the pipeline
        #10 rst = 0;

        // Run simulation
        #300;

        // Display register values
        $display("==================================");
        $display("MIPS Pipeline Forwarding Test");
        $display("==================================");

        $display("Register 0 = %h",
            uut.stage2_decode.rf0.registers[0]);

        $display("Register 1 = %h",
            uut.stage2_decode.rf0.registers[1]);

        $display("Register 2 = %h",
            uut.stage2_decode.rf0.registers[2]);

        $display("Register 3 = %h",
            uut.stage2_decode.rf0.registers[3]);

        $finish;
    end

    // Monitor forwarding signals
    initial begin
        $monitor(
            "Time=%0t ForwardA=%b ForwardB=%b ALUResult=%h WBData=%h",
            $time,
            uut.ForwardA,
            uut.ForwardB,
            uut.ex_mem_alu_result,
            uut.wb_write_data
        );
    end

endmodule