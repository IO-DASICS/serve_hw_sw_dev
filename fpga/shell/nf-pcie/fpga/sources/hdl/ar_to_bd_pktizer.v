module ar_to_bd_pktizer (
    //AXI-Stream slave I/F for AR-to-stream request input
	s_axis_ar_req_tdata,
	s_axis_ar_req_tlast,
	s_axis_ar_req_tkeep,
	s_axis_ar_req_tvalid,
	s_axis_ar_req_tready,

    //AXI-Stream master I/F to BD format data output
	m_axis_h2c_byp_st_tdata,
	m_axis_h2c_byp_st_tlast,
	m_axis_h2c_byp_st_tkeep,
	m_axis_h2c_byp_st_tvalid,
	m_axis_h2c_byp_st_tready,
);

//AXI-Stream master I/F for AR-to-stream request output
input  [ 63 : 0]                   s_axis_ar_req_tdata;
input                              s_axis_ar_req_tlast;
input  [  7 : 0]                   s_axis_ar_req_tkeep;
input                              s_axis_ar_req_tvalid;
output                             s_axis_ar_req_tready;

//AXI-Stream master I/F to BD format data output
output  [ 95 : 0]                  m_axis_h2c_byp_st_tdata;
output                             m_axis_h2c_byp_st_tlast;
output  [ 11 : 0]                  m_axis_h2c_byp_st_tkeep;
output                             m_axis_h2c_byp_st_tvalid;
input                              m_axis_h2c_byp_st_tready;

/*encapsulation of an AR request as a AXI-Stream packet
 * 64-bit length single-beat packet
 * 63:62 2-bit reserved as zero
 * 61:59 3-bit ARID
 * 58:11 48-bit AR address
 * 10: 3 8-bit AR burst length
 *  2: 0 3-bit AR burst size (7, indicating 128-bit)
 */
wire  [ 63 : 0 ]   ar_req_in;
wire  [  8 : 0 ]   burst_len;

assign ar_req_in = {64{s_axis_ar_req_tvalid}} & s_axis_ar_req_tdata;
assign burst_len = {1'b0, ar_req_in[10:3]} + 9'd1;

/* encapsulation of AR signals to QDMA bypass BD format 
 * 96-bit length single-beat packet
 * 95:32  64-bit bypass BD address
 * 31:30  2-bit reserved zero
 * 29:14  16-bit bypass BD length
 * 13:11  3-bit bypass port ID (i.e., ARID)
 * 10: 0  11-bit bypass BD qid 
 */
wire [ 63 : 0 ]     h2c_byp_in_st_addr;
wire [ 15 : 0 ]     h2c_byp_in_st_len;
wire [  2 : 0 ]     h2c_byp_in_st_port_id;
wire [ 10 : 0 ]     h2c_byp_in_st_qid;

assign h2c_byp_in_st_addr    = {24'd0, ar_req_in[50:11]};
assign h2c_byp_in_st_len     = {burst_len, 7'd0}; /*FIXME: assume each data beat is 128-bit*/
assign h2c_byp_in_st_qid     = {4'd0,  ar_req_in[57:51]};
assign h2c_byp_in_st_port_id = ar_req_in[61:59];

assign m_axis_h2c_byp_st_tdata  = {h2c_byp_in_st_addr, 
                                   2'd0, 
                                   h2c_byp_in_st_len, 
                                   h2c_byp_in_st_port_id, 
                                   h2c_byp_in_st_qid};
assign m_axis_h2c_byp_st_tkeep  = 12'hFFFFFF;
assign m_axis_h2c_byp_st_tvalid = s_axis_ar_req_tvalid;
assign m_axis_h2c_byp_st_tlast  = s_axis_ar_req_tlast;
assign s_axis_ar_req_tready = m_axis_h2c_byp_st_tready;

endmodule