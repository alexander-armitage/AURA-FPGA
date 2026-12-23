`timescale 1ns/1ps
module ddr_sweep_tb;
    reg clk = 0, resetn = 0, calibrated = 0;
    always #5 clk = ~clk;
    wire [27:0] aw, ar, failure_address;
    wire awvalid, arvalid, wvalid, wlast, bready, rready;
    wire [127:0] wd, expected, actual;
    wire [31:0] passes;
    wire [3:0] failure;
    reg [127:0] memory [0:511];
    reg [9:0] writes = 0, reads = 0;
    reg [8:0] next_write = 0, next_read = 0;
    reg writing = 0, reading = 0, bvalid = 0;
    integer cycles = 0;
    wire awready = !writing && !bvalid && cycles[1];
    wire wready = writing && cycles[0];
    wire arready = !reading && cycles[2];
    wire rvalid = reading && cycles[1];
    wire inject = (passes == 2 && next_read == 300);
    wire [127:0] rd = memory[next_read] ^ inject;
    ddr_sweep #(.LAST_PAGE(1)) dut(
        .clk(clk), .resetn(resetn), .calibrated(calibrated),
        .m_axi_awaddr(aw), .m_axi_araddr(ar),
        .m_axi_awvalid(awvalid), .m_axi_awready(awready),
        .m_axi_arvalid(arvalid), .m_axi_arready(arready),
        .m_axi_wvalid(wvalid), .m_axi_wready(wready),
        .m_axi_wdata(wd), .m_axi_wlast(wlast),
        .m_axi_bready(bready), .m_axi_bvalid(bvalid), .m_axi_bresp(2'b00),
        .m_axi_rdata(rd), .m_axi_rvalid(rvalid), .m_axi_rready(rready),
        .m_axi_rlast(&next_read[7:0]), .m_axi_rresp(2'b00),
        .passes(passes), .failure(failure), .failure_address(failure_address),
        .expected_at_failure(expected), .actual_at_failure(actual)
    );
    always @(posedge clk) begin
        cycles <= cycles + 1;
        if (cycles == 4) resetn <= 1;
        if (cycles == 12) calibrated <= 1;
        if (awvalid && awready) begin
            if (aw != {15'b0,writes[8:0],4'b0}) $fatal(1,"write address");
            next_write <= aw[12:4];
            writing <= 1;
        end
        if (wvalid && wready) begin
            if (wlast != (&next_write[7:0])) $fatal(1,"WLAST");
            memory[next_write] <= wd;
            next_write <= next_write + 1'b1;
            writes <= writes + 1'b1;
            if (wlast) begin writing <= 0; bvalid <= 1; end
        end
        if (bvalid && bready) bvalid <= 0;
        if (arvalid && arready) begin
            if (ar != {15'b0,reads[8:0],4'b0}) $fatal(1,"read address");
            if (writes[8:0] != 0) $fatal(1,"incomplete write sweep");
            reading <= 1;
            next_read <= ar[12:4];
        end
        if (rvalid && rready) begin
            reads <= reads + 1'b1;
            next_read <= next_read + 1'b1;
            if (&next_read[7:0]) reading <= 0;
        end
        if (failure) begin
            if (passes != 2 || failure != 1 || failure_address != 4800 ||
                (expected ^ actual) != 1) $fatal(1,"unexpected diagnostic");
            $display("SIM PASS: two sweeps, injected bit error caught at byte 4800");
            $finish;
        end
        if (cycles > 20000) $fatal(1,"timeout");
    end
endmodule
