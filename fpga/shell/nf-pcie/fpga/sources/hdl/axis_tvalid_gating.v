module axis_tvalid_gating (
    input                               s_axib_aclk,
    input                               s_axib_aresetn,

    input                               h2c_is_data_queue,
        
    input 						        m_axis_ic_in_tvalid0,
    input 						        m_axis_ic_in_tvalid1,
    input 						        m_axis_ic_in_tvalid2,
    input 						        m_axis_ic_in_tvalid3,
    input 						        m_axis_ic_in_tvalid4,
    input 						        m_axis_ic_in_tvalid5,
    input 						        m_axis_ic_in_tvalid6,
    input 						        m_axis_ic_in_tvalid7,
    input 						        m_axis_ic_in_tready0,
    input 						        m_axis_ic_in_tready1,
    input 						        m_axis_ic_in_tready2,
    input 						        m_axis_ic_in_tready3,
    input 						        m_axis_ic_in_tready4,
    input 						        m_axis_ic_in_tready5,
    input 						        m_axis_ic_in_tready6,
    input 						        m_axis_ic_in_tready7,
    input 						        m_axis_ic_in_tlast0,
    input 						        m_axis_ic_in_tlast1,
    input 						        m_axis_ic_in_tlast2,
    input 						        m_axis_ic_in_tlast3,
    input 						        m_axis_ic_in_tlast4,
    input 						        m_axis_ic_in_tlast5,
    input 						        m_axis_ic_in_tlast6,
    input 						        m_axis_ic_in_tlast7,
    input [ 2 : 0 ]                     s_axis_h2c_tuser,
    input                               s_axis_h2c_tvalid,
    input                               s_axis_h2c_tready,
    input                               s_axis_h2c_tlast,
    output 					            s_axis_ic_out_tvalid0,
    output 					            s_axis_ic_out_tvalid1,
    output 					            s_axis_ic_out_tvalid2,
    output 					            s_axis_ic_out_tvalid3,
    output 					            s_axis_ic_out_tvalid4,
    output 					            s_axis_ic_out_tvalid5,
    output 					            s_axis_ic_out_tvalid6,
    output 					            s_axis_ic_out_tvalid7,
    output [23:0]                       ar_req_gating_regs
);

    reg     [7:0]                       axib_ar_req_gating;
    wire 	[7:0]						m_axis_ic_in_tvalid;
    wire 	[7:0]						m_axis_ic_in_tready;
    wire 	[7:0]						m_axis_ic_in_tlast;
    wire 	[7:0]						m_axis_ic_in_req_submitted;

    assign m_axis_ic_in_req_submitted = m_axis_ic_in_tready & m_axis_ic_in_tvalid & m_axis_ic_in_tlast;
    assign s_axis_ic_req_cmpled = s_axis_h2c_tready & s_axis_h2c_tvalid & s_axis_h2c_tlast;
    
    assign m_axis_ic_in_tready = {
        m_axis_ic_in_tready7,
        m_axis_ic_in_tready6,
        m_axis_ic_in_tready5,
        m_axis_ic_in_tready4,
        m_axis_ic_in_tready3,
        m_axis_ic_in_tready2,
        m_axis_ic_in_tready1,
        m_axis_ic_in_tready0
    };
    
    assign m_axis_ic_in_tvalid = {
        m_axis_ic_in_tvalid7,
        m_axis_ic_in_tvalid6,
        m_axis_ic_in_tvalid5,
        m_axis_ic_in_tvalid4,
        m_axis_ic_in_tvalid3,
        m_axis_ic_in_tvalid2,
        m_axis_ic_in_tvalid1,
        m_axis_ic_in_tvalid0
    };
    
    assign m_axis_ic_in_tlast = {
        m_axis_ic_in_tlast7,
        m_axis_ic_in_tlast6,
        m_axis_ic_in_tlast5,
        m_axis_ic_in_tlast4,
        m_axis_ic_in_tlast3,
        m_axis_ic_in_tlast2,
        m_axis_ic_in_tlast1,
        m_axis_ic_in_tlast0
    };
    
    assign s_axis_ic_out_tvalid = {
        s_axis_ic_out_tvalid7,
        s_axis_ic_out_tvalid6,
        s_axis_ic_out_tvalid5,
        s_axis_ic_out_tvalid4,
        s_axis_ic_out_tvalid3,
        s_axis_ic_out_tvalid2,
        s_axis_ic_out_tvalid1,
        s_axis_ic_out_tvalid0
    };

    assign ar_req_gating_regs = {
        m_axis_ic_in_tvalid,
        s_axis_ic_out_tvalid,
        axib_ar_req_gating
    };
    
    assign s_axis_ic_out_tvalid0 = m_axis_ic_in_tvalid[0] & ~axib_ar_req_gating[0];
    assign s_axis_ic_out_tvalid1 = m_axis_ic_in_tvalid[1] & ~axib_ar_req_gating[1];
    assign s_axis_ic_out_tvalid2 = m_axis_ic_in_tvalid[2] & ~axib_ar_req_gating[2];
    assign s_axis_ic_out_tvalid3 = m_axis_ic_in_tvalid[3] & ~axib_ar_req_gating[3];
    assign s_axis_ic_out_tvalid4 = m_axis_ic_in_tvalid[4] & ~axib_ar_req_gating[4];
    assign s_axis_ic_out_tvalid5 = m_axis_ic_in_tvalid[5] & ~axib_ar_req_gating[5];
    assign s_axis_ic_out_tvalid6 = m_axis_ic_in_tvalid[6] & ~axib_ar_req_gating[6];
    assign s_axis_ic_out_tvalid7 = m_axis_ic_in_tvalid[7] & ~axib_ar_req_gating[7];

    always @ (posedge s_axib_aclk)
    begin
        if (s_axib_aresetn == 1'b0)
            axib_ar_req_gating <= 8'b10000000;

        // Gating on when one AR transaction is drained from the request FIFO
        else if(m_axis_ic_in_req_submitted)
            axib_ar_req_gating <= axib_ar_req_gating | m_axis_ic_in_req_submitted;

        // Gating off when the entire R packets are received
        else if (h2c_is_data_queue & s_axis_ic_req_cmpled)
            axib_ar_req_gating[s_axis_h2c_tuser] <= 1'b0;
    end

endmodule