module ddr_sweep #(
    parameter [15:0] LAST_PAGE = 16'hffff
)(
    (* X_INTERFACE_PARAMETER = "ASSOCIATED_BUSIF M_AXI, ASSOCIATED_RESET resetn" *)
    input wire clk,
    (* X_INTERFACE_PARAMETER = "POLARITY ACTIVE_LOW" *) input wire resetn,
    input wire calibrated,
    output wire [27:0] m_axi_awaddr, m_axi_araddr,
    output wire [7:0] m_axi_awlen, m_axi_arlen,
    output wire [2:0] m_axi_awsize, m_axi_arsize,
    output wire [1:0] m_axi_awburst, m_axi_arburst,
    output reg m_axi_awvalid, m_axi_arvalid,
    input wire m_axi_awready, m_axi_arready,
    output wire [127:0] m_axi_wdata,
    output wire [15:0] m_axi_wstrb,
    output wire m_axi_wlast,
    output reg m_axi_wvalid,
    input wire m_axi_wready,
    input wire [1:0] m_axi_bresp, m_axi_rresp,
    input wire m_axi_bvalid, m_axi_rvalid, m_axi_rlast,
    input wire [127:0] m_axi_rdata,
    output wire m_axi_bready, m_axi_rready,
    output reg [31:0] passes = 0,
    output reg [3:0] failure = 0,
    output reg [27:0] failure_address = 0,
    output reg [127:0] expected_at_failure = 0, actual_at_failure = 0,
    output wire [27:0] progress,
    output reg reading = 0,
    output wire pass_led
);
    // A page is one aligned 4 KiB INCR burst: 256 beats of 16 bytes.
    reg [15:0] page = 0;
    reg [7:0] beat = 0;
    reg active = 0;
    assign progress = {page, beat, 4'b0};
    assign m_axi_awaddr = {page, 12'b0};
    assign m_axi_araddr = m_axi_awaddr;
    assign m_axi_awlen = 255;
    assign m_axi_arlen = 255;
    assign m_axi_awsize = 4;
    assign m_axi_arsize = 4;
    assign m_axi_awburst = 1;
    assign m_axi_arburst = 1;
    assign m_axi_wstrb = 16'hffff;
    assign m_axi_wlast = &beat;
    assign m_axi_bready = active && !reading && !m_axi_wvalid && !m_axi_awvalid;
    assign m_axi_rready = active && reading && !m_axi_arvalid;
    assign pass_led = (passes != 0) && (failure == 0);

    // Each beat has a unique address signature. Adjacent passes complement
    // every bit; each pair adds a new seed. Rotations mix the four word lanes.
    wire [31:0] addr_tag = {beat, page, beat} ^ {page, ~page};
    // Preserve the full address injectively in lane zero.
    wire [31:0] key = {8'h5a,page,beat} ^ {passes[15:1],passes[31:15]}
                      ^ {32{passes[0]}};
    wire [31:0] mixed = addr_tag ^ key;
    wire [127:0] pattern = { {mixed[10:0],mixed[31:11]} ^ 32'h7983a65c,
                              {key[16:0],key[31:17]} ^ 32'hc69b35e2,
                              mixed ^ 32'h35c4a796, key ^ 32'h96a53cc3 };
    assign m_axi_wdata = pattern;

    wire write_done = m_axi_bready && m_axi_bvalid;
    wire read_beat = m_axi_rready && m_axi_rvalid;
    wire read_done = read_beat && (&beat);
    wire [3:0] errors = {write_done && (m_axi_bresp != 0),
                          read_beat && (m_axi_rresp != 0),
                          read_beat && (m_axi_rlast != (&beat)),
                          read_beat && (m_axi_rdata != pattern)};
    always @(posedge clk) begin
        if (!resetn) begin
            page <= 0;
            beat <= 0;
            active <= 0;
            reading <= 0;
            passes <= 0;
            failure <= 0;
            failure_address <= 0;
            expected_at_failure <= 0;
            actual_at_failure <= 0;
            m_axi_awvalid <= 0;
            m_axi_arvalid <= 0;
            m_axi_wvalid <= 0;
        end else if (failure == 0) begin
            if (!active && calibrated) begin
                active <= 1;
                m_axi_awvalid <= 1;
                m_axi_wvalid <= 1;
            end
            if (m_axi_awvalid && m_axi_awready) m_axi_awvalid <= 0;
            if (m_axi_arvalid && m_axi_arready) m_axi_arvalid <= 0;
            if (m_axi_wvalid && m_axi_wready) begin
                if (&beat) m_axi_wvalid <= 0;
                else beat <= beat + 1'b1;
            end
            if (read_beat) beat <= beat + 1'b1;
            if (errors != 0) begin
                failure <= errors;
                failure_address <= write_done ? m_axi_awaddr : progress;
                expected_at_failure <= pattern;
                actual_at_failure <= m_axi_rdata;
                active <= 0;
            end else if (write_done || read_done) begin
                beat <= 0;
                page <= page + 1'b1;
                if (page == LAST_PAGE) begin
                    page <= 0;
                    reading <= !reading;
                    if (reading) passes <= passes + 1'b1;
                end
                if (reading == (page == LAST_PAGE)) begin
                    m_axi_awvalid <= 1;
                    m_axi_wvalid <= 1;
                end else begin
                    m_axi_arvalid <= 1;
                end
            end
        end
    end
endmodule
