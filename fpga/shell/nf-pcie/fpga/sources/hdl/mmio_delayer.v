// -----------------------------------------------------------------------------
// Module: dynamic_handshake_delayer
// Description: 通用的握手延时器 (保持不变)
// -----------------------------------------------------------------------------
module dynamic_handshake_delayer #(
    parameter CNT_WIDTH = 32
)(
    input                 clk,
    input                 aresetn,
    input [CNT_WIDTH-1:0] delay_val,
    input                 din_valid,
    output                din_ready,
    output                dout_valid,
    input                 dout_ready
);
    reg [CNT_WIDTH-1:0] cnt;
    wire block = (cnt != 0);

    assign dout_valid = din_valid & (!block);
    assign din_ready  = dout_ready & (!block);

    wire handshake_fire = dout_valid & dout_ready;
    wire countdown_en = din_valid & block;

    always @(posedge clk) begin
        if (!aresetn) begin
            cnt <= 0;
        end else begin
            if (handshake_fire) begin
                cnt <= delay_val;
            end else if (countdown_en) begin
                cnt <= cnt - 1'b1;
            end
        end
    end
endmodule

// -----------------------------------------------------------------------------
// Module: mmio_delayer
// Description: AXI-Lite 配置的流量整形器
// Fix: 引入状态位索引参数 (BIT_*)，消除 w_cs[0] 这种不可读的写法
// -----------------------------------------------------------------------------
module mmio_delayer (
    input         clk,
    input         aresetn,

    // AXI-Lite Interface
    input  [31:0]  s_axil_awaddr,
    input          s_axil_awvalid,
    output         s_axil_awready,

    input  [31:0]  s_axil_wdata,
    input          s_axil_wvalid,
    output         s_axil_wready,

    output [ 1:0]  s_axil_bresp,
    output         s_axil_bvalid,
    input          s_axil_bready,

    input  [31:0]  s_axil_araddr,
    input          s_axil_arvalid,
    output         s_axil_arready,

    output reg [31:0] s_axil_rdata,
    output [ 1:0]  s_axil_rresp,
    output         s_axil_rvalid,
    input          s_axil_rready,

    // Delayer Interface (LPD/FPD)
    input          s_axi_lpd_rready,
    output         s_axi_lpd_rvalid,
    input          s_axi_lpd_bready,
    output         s_axi_lpd_bvalid,
    output         m_axi_lpd_rready,
    input          m_axi_lpd_rvalid,
    output         m_axi_lpd_bready,
    input          m_axi_lpd_bvalid,

    input          s_axi_fpd_rready,
    output         s_axi_fpd_rvalid,
    input          s_axi_fpd_bready,
    output         s_axi_fpd_bvalid,
    output         m_axi_fpd_rready,
    input          m_axi_fpd_rvalid,
    output         m_axi_fpd_bready,
    input          m_axi_fpd_bvalid
);

    // ---------------------------------------------------------
    // 1. AXI-Lite Write Channel State Machine
    // ---------------------------------------------------------
    
    // Step 1: 定义状态位的索引 (Bit Indices)
    localparam BIT_W_IDLE    = 0;
    localparam BIT_W_AW_DONE = 1;
    localparam BIT_W_W_DONE  = 2;
    localparam BIT_W_RESP    = 3;

    // Step 2: 利用索引定义独热码状态向量 (State Vectors)
    localparam W_IDLE    = 4'b1 << BIT_W_IDLE;
    localparam W_AW_DONE = 4'b1 << BIT_W_AW_DONE;
    localparam W_W_DONE  = 4'b1 << BIT_W_W_DONE;
    localparam W_RESP    = 4'b1 << BIT_W_RESP;

    reg [3:0] w_cs, w_ns;
    reg [31:0] reg_delay_val;
    wire       reg_write_en; 

    // Segment 1: Sequential State Update
    always @(posedge clk) begin
        if (!aresetn) w_cs <= W_IDLE;
        else          w_cs <= w_ns;
    end

    // Segment 2: Combinational Next State Logic
    always @(*) begin
        w_ns = w_cs;
        case (w_cs)
            W_IDLE: begin
                if (s_axil_awvalid && s_axil_wvalid)
                    w_ns = W_RESP;
                else if (s_axil_awvalid)
                    w_ns = W_AW_DONE;
                else if (s_axil_wvalid)
                    w_ns = W_W_DONE;
            end

            W_AW_DONE: begin
                if (s_axil_wvalid)
                    w_ns = W_RESP;
            end

            W_W_DONE: begin
                if (s_axil_awvalid)
                    w_ns = W_RESP;
            end

            W_RESP: begin
                if (s_axil_bready)
                    w_ns = W_IDLE;
            end
            
            default: w_ns = W_IDLE;
        endcase
    end

    // Segment 3: Output Logic (Assign based with Parameters)
    // ------------------------------------------------------
    // 使用 w_cs[BIT_NAME] 替代 w_cs[0]，可读性大幅提升
    
    // awready: IDLE (等待任何输入) 或 W_DONE (已收数据，等地址)
    assign s_axil_awready = w_cs[BIT_W_IDLE] | w_cs[BIT_W_W_DONE]; 
    
    // wready:  IDLE (等待任何输入) 或 AW_DONE (已收地址，等数据)
    assign s_axil_wready  = w_cs[BIT_W_IDLE] | w_cs[BIT_W_AW_DONE];
    
    // bvalid:  RESP 状态
    assign s_axil_bvalid  = w_cs[BIT_W_RESP];
    
    assign s_axil_bresp   = 2'b00; // OKAY

    // reg_write_en: 产生写使能脉冲
    assign reg_write_en = (w_cs[BIT_W_IDLE] & s_axil_awvalid & s_axil_wvalid) | 
                          (w_cs[BIT_W_AW_DONE] & s_axil_wvalid) | 
                          (w_cs[BIT_W_W_DONE] & s_axil_awvalid);

    // Register Write Logic
    always @(posedge clk) begin
        if (!aresetn) begin
            reg_delay_val <= 32'd0;
        end else if (reg_write_en) begin
            reg_delay_val <= s_axil_wdata;
        end
    end

    // ---------------------------------------------------------
    // 2. AXI-Lite Read Channel State Machine
    // ---------------------------------------------------------

    // Step 1: 定义状态位的索引
    localparam BIT_R_IDLE = 0;
    localparam BIT_R_RESP = 1;

    // Step 2: 定义状态向量
    localparam R_IDLE = 2'b1 << BIT_R_IDLE;
    localparam R_RESP = 2'b1 << BIT_R_RESP;

    reg [1:0] r_cs, r_ns;
    wire      rdata_latch_en;

    // Segment 1: Sequential State Update
    always @(posedge clk) begin
        if (!aresetn) r_cs <= R_IDLE;
        else          r_cs <= r_ns;
    end

    // Segment 2: Combinational Next State Logic
    always @(*) begin
        r_ns = r_cs;
        case (r_cs)
            R_IDLE: begin
                if (s_axil_arvalid)
                    r_ns = R_RESP;
            end

            R_RESP: begin
                if (s_axil_rready)
                    r_ns = R_IDLE;
            end
            
            default: r_ns = R_IDLE;
        endcase
    end

    // Segment 3: Output Logic (Assign based with Parameters)
    // ------------------------------------------------------

    // arready: IDLE 状态
    assign s_axil_arready = r_cs[BIT_R_IDLE];

    // rvalid:  RESP 状态
    assign s_axil_rvalid  = r_cs[BIT_R_RESP];

    assign s_axil_rresp   = 2'b00; // OKAY

    // rdata_latch_en: IDLE 状态且收到读地址
    assign rdata_latch_en = r_cs[BIT_R_IDLE] & s_axil_arvalid;

    // Read Data Logic
    always @(posedge clk) begin
        if (!aresetn) begin
            s_axil_rdata <= 32'd0;
        end else if (rdata_latch_en) begin
            s_axil_rdata <= reg_delay_val;
        end
    end
    
    // ---------------------------------------------------------
    // 3. Traffic Shaper Instantiations
    // ---------------------------------------------------------
    // (实例化部分保持不变)
    
    dynamic_handshake_delayer u_lpd_r_delayer (
        .clk        (clk),
        .aresetn    (aresetn),
        .delay_val  (reg_delay_val),
        .din_valid  (m_axi_lpd_rvalid),
        .din_ready  (m_axi_lpd_rready),
        .dout_valid (s_axi_lpd_rvalid),
        .dout_ready (s_axi_lpd_rready)
    );

    dynamic_handshake_delayer u_lpd_b_delayer (
        .clk        (clk),
        .aresetn    (aresetn),
        .delay_val  (reg_delay_val),
        .din_valid  (m_axi_lpd_bvalid),
        .din_ready  (m_axi_lpd_bready),
        .dout_valid (s_axi_lpd_bvalid),
        .dout_ready (s_axi_lpd_bready)
    );

    dynamic_handshake_delayer u_fpd_r_delayer (
        .clk        (clk),
        .aresetn    (aresetn),
        .delay_val  (reg_delay_val),
        .din_valid  (m_axi_fpd_rvalid),
        .din_ready  (m_axi_fpd_rready),
        .dout_valid (s_axi_fpd_rvalid),
        .dout_ready (s_axi_fpd_rready)
    );

    dynamic_handshake_delayer u_fpd_b_delayer (
        .clk        (clk),
        .aresetn    (aresetn),
        .delay_val  (reg_delay_val),
        .din_valid  (m_axi_fpd_bvalid),
        .din_ready  (m_axi_fpd_bready),
        .dout_valid (s_axi_fpd_bvalid),
        .dout_ready (s_axi_fpd_bready)
    );

endmodule