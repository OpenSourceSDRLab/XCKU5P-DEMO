
`timescale 1 ns / 1 ps

	module uart2master #
	(
		// Users to add parameters here

		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Master Bus Interface M00_AXI
		parameter  C_M00_AXI_START_DATA_VALUE	= 32'hAA000000,
		parameter  C_M00_AXI_TARGET_SLAVE_BASE_ADDR	= 32'h40000000,
		parameter integer C_M00_AXI_ADDR_WIDTH	= 32,
		parameter integer C_M00_AXI_DATA_WIDTH	= 32,
		parameter integer C_M00_AXI_TRANSACTIONS_NUM	= 4
	)
	(
		// Users to add ports here
input  rxd ,
output txd ,
output RxD_data_ready,
output [7:0] RxD_data,st,
		// User ports ends
		// Do not modify the ports beyond this line
		
		// Ports of Axi Master Bus Interface M00_AXI
 
		input wire  m00_axi_aclk,
		input wire  m00_axi_aresetn,
		output wire [C_M00_AXI_ADDR_WIDTH-1 : 0] m00_axi_awaddr,
		output wire [2 : 0] m00_axi_awprot,
		output wire  m00_axi_awvalid,
		input wire  m00_axi_awready,
		output wire [C_M00_AXI_DATA_WIDTH-1 : 0] m00_axi_wdata,
		output wire [C_M00_AXI_DATA_WIDTH/8-1 : 0] m00_axi_wstrb,
		output wire  m00_axi_wvalid,
		input wire  m00_axi_wready,
		input wire [1 : 0] m00_axi_bresp,
		input wire  m00_axi_bvalid,
		output wire  m00_axi_bready,
		output wire [C_M00_AXI_ADDR_WIDTH-1 : 0] m00_axi_araddr,
		output wire [2 : 0] m00_axi_arprot,
		output wire  m00_axi_arvalid,
		input wire  m00_axi_arready,
		input wire [C_M00_AXI_DATA_WIDTH-1 : 0] m00_axi_rdata,
		input wire [1 : 0] m00_axi_rresp,
		input wire  m00_axi_rvalid,
		output wire  m00_axi_rready
	);
// Instantiation of Axi Bus Interface M00_AXI
	uart2master_master_lite_v1_0_M00_AXI # ( 
		.C_M_START_DATA_VALUE(C_M00_AXI_START_DATA_VALUE),
		.C_M_TARGET_SLAVE_BASE_ADDR(C_M00_AXI_TARGET_SLAVE_BASE_ADDR),
		.C_M_AXI_ADDR_WIDTH(C_M00_AXI_ADDR_WIDTH),
		.C_M_AXI_DATA_WIDTH(C_M00_AXI_DATA_WIDTH),
		.C_M_TRANSACTIONS_NUM(C_M00_AXI_TRANSACTIONS_NUM)
	) uart2master_master_lite_v1_0_M00_AXI_inst (
		.INIT_AXI_TXN(0),
		.ERROR(m00_axi_error),
		.TXN_DONE(m00_axi_txn_done),
		.M_AXI_ACLK(m00_axi_aclk),
		.M_AXI_ARESETN(m00_axi_aresetn),
		.M_AXI_AWADDR(m00_axi_awaddr),
		.M_AXI_AWPROT(m00_axi_awprot),
		.M_AXI_AWVALID(m00_axi_awvalid),
		.M_AXI_AWREADY(m00_axi_awready),
		.M_AXI_WDATA(m00_axi_wdata),
		.M_AXI_WSTRB(m00_axi_wstrb),
		.M_AXI_WVALID(m00_axi_wvalid),
		.M_AXI_WREADY(m00_axi_wready),
		.M_AXI_BRESP(m00_axi_bresp),
		.M_AXI_BVALID(m00_axi_bvalid),
		.M_AXI_BREADY(m00_axi_bready),
		.M_AXI_ARADDR(m00_axi_araddr),
		.M_AXI_ARPROT(m00_axi_arprot),
		.M_AXI_ARVALID(m00_axi_arvalid),
		.M_AXI_ARREADY(m00_axi_arready),
		.M_AXI_RDATA(m00_axi_rdata),
		.M_AXI_RRESP(m00_axi_rresp),
		.M_AXI_RVALID(m00_axi_rvalid),
		.M_AXI_RREADY(m00_axi_rready),
	.RxD_data_ready( RxD_data_ready ) , 
	.RxD_data ( RxD_data ) ,
	.st(st), 
		.txd( txd ) ,
		.rxd( rxd )
	);

	// Add user logic here

	// User logic ends

	endmodule

////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////
// RS-232 RX and TX module
// (c) fpga4fun.com & KNJN LLC - 2003 to 2016

// The RS-232 settings are fixed
// TX: 8-bit data, 2 stop, no-parity
// RX: 8-bit data, 1 stop, no-parity (the receiver can accept more stop bits of course)

//`define SIMULATION   // in this mode, TX outputs one bit per clock cycle
                       // and RX receives one bit per clock cycle (for fast simulations)

////////////////////////////////////////////////////////
module async_transmitter(
	input clk,
	input TxD_start,
	input [7:0] TxD_data,
	output TxD,
	output TxD_busy
);

// Assert TxD_start for (at least) one clock cycle to start transmission of TxD_data
// TxD_data is latched so that it doesn't have to stay valid while it is being sent

parameter ClkFrequency = 1000*1000*100; // 100MHz
parameter Baud = 115200;

generate
	if(ClkFrequency<Baud*8 && (ClkFrequency % Baud!=0)) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Frequency incompatible with requested Baud rate");
endgenerate

////////////////////////////////
`ifdef SIMULATION
wire BitTick = 1'b1;  // output one bit per clock cycle
`else
wire BitTick;
BaudTickGen #(ClkFrequency, Baud) tickgen(.clk(clk), .enable(TxD_busy), .tick(BitTick));
`endif

reg [3:0] TxD_state = 0;
wire TxD_ready = (TxD_state==0);
assign TxD_busy = ~TxD_ready;

reg [7:0] TxD_shift = 0;
always @(posedge clk)
begin
	if(TxD_ready & TxD_start)
		TxD_shift <= TxD_data;
	else
	if(TxD_state[3] & BitTick)
		TxD_shift <= (TxD_shift >> 1);

	case(TxD_state)
		4'b0000: if(TxD_start) TxD_state <= 4'b0100;
		4'b0100: if(BitTick) TxD_state <= 4'b1000;  // start bit
		4'b1000: if(BitTick) TxD_state <= 4'b1001;  // bit 0
		4'b1001: if(BitTick) TxD_state <= 4'b1010;  // bit 1
		4'b1010: if(BitTick) TxD_state <= 4'b1011;  // bit 2
		4'b1011: if(BitTick) TxD_state <= 4'b1100;  // bit 3
		4'b1100: if(BitTick) TxD_state <= 4'b1101;  // bit 4
		4'b1101: if(BitTick) TxD_state <= 4'b1110;  // bit 5
		4'b1110: if(BitTick) TxD_state <= 4'b1111;  // bit 6
		4'b1111: if(BitTick) TxD_state <= 4'b0010;  // bit 7
		4'b0010: if(BitTick) TxD_state <= 4'b0011;  // stop1
		4'b0011: if(BitTick) TxD_state <= 4'b0000;  // stop2
		default: if(BitTick) TxD_state <= 4'b0000;
	endcase
end

assign TxD = (TxD_state<4) | (TxD_state[3] & TxD_shift[0]);  // put together the start, data and stop bits
endmodule


////////////////////////////////////////////////////////
module async_receiver(
	input clk,
	input RxD,
	output reg RxD_data_ready = 0,
	output reg [7:0] RxD_data = 0,  // data received, valid only (for one clock cycle) when RxD_data_ready is asserted

	// We also detect if a gap occurs in the received stream of characters
	// That can be useful if multiple characters are sent in burst
	//  so that multiple characters can be treated as a "packet"
	output RxD_idle,  // asserted when no data has been received for a while
	output reg RxD_endofpacket = 0  // asserted for one clock cycle when a packet has been detected (i.e. RxD_idle is going high)
);

parameter ClkFrequency = 1000*1000*100; // 100MHz
parameter Baud = 115200;

parameter Oversampling = 8;  // needs to be a power of 2
// we oversample the RxD line at a fixed rate to capture each RxD data bit at the "right" time
// 8 times oversampling by default, use 16 for higher quality reception

generate
	if(ClkFrequency<Baud*Oversampling) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Frequency too low for current Baud rate and oversampling");
	if(Oversampling<8 || ((Oversampling & (Oversampling-1))!=0)) ASSERTION_ERROR PARAMETER_OUT_OF_RANGE("Invalid oversampling value");
endgenerate

////////////////////////////////
reg [3:0] RxD_state = 0;

`ifdef SIMULATION
wire RxD_bit = RxD;
wire sampleNow = 1'b1;  // receive one bit per clock cycle

`else
wire OversamplingTick;
BaudTickGen #(ClkFrequency, Baud, Oversampling) tickgen(.clk(clk), .enable(1'b1), .tick(OversamplingTick));

// synchronize RxD to our clk domain
reg [1:0] RxD_sync = 2'b11;
always @(posedge clk) if(OversamplingTick) RxD_sync <= {RxD_sync[0], RxD};

// and filter it
reg [1:0] Filter_cnt = 2'b11;
reg RxD_bit = 1'b1;

always @(posedge clk)
if(OversamplingTick)
begin
	if(RxD_sync[1]==1'b1 && Filter_cnt!=2'b11) Filter_cnt <= Filter_cnt + 1'd1;
	else 
	if(RxD_sync[1]==1'b0 && Filter_cnt!=2'b00) Filter_cnt <= Filter_cnt - 1'd1;

	if(Filter_cnt==2'b11) RxD_bit <= 1'b1;
	else
	if(Filter_cnt==2'b00) RxD_bit <= 1'b0;
end

// and decide when is the good time to sample the RxD line
function integer log2(input integer v); begin log2=0; while(v>>log2) log2=log2+1; end endfunction
localparam l2o = log2(Oversampling);
reg [l2o-2:0] OversamplingCnt = 0;
always @(posedge clk) if(OversamplingTick) OversamplingCnt <= (RxD_state==0) ? 1'd0 : OversamplingCnt + 1'd1;
wire sampleNow = OversamplingTick && (OversamplingCnt==Oversampling/2-1);
`endif

// now we can accumulate the RxD bits in a shift-register
always @(posedge clk)
case(RxD_state)
	4'b0000: if(~RxD_bit) RxD_state <= `ifdef SIMULATION 4'b1000 `else 4'b0001 `endif;  // start bit found?
	4'b0001: if(sampleNow) RxD_state <= 4'b1000;  // sync start bit to sampleNow
	4'b1000: if(sampleNow) RxD_state <= 4'b1001;  // bit 0
	4'b1001: if(sampleNow) RxD_state <= 4'b1010;  // bit 1
	4'b1010: if(sampleNow) RxD_state <= 4'b1011;  // bit 2
	4'b1011: if(sampleNow) RxD_state <= 4'b1100;  // bit 3
	4'b1100: if(sampleNow) RxD_state <= 4'b1101;  // bit 4
	4'b1101: if(sampleNow) RxD_state <= 4'b1110;  // bit 5
	4'b1110: if(sampleNow) RxD_state <= 4'b1111;  // bit 6
	4'b1111: if(sampleNow) RxD_state <= 4'b0010;  // bit 7
	4'b0010: if(sampleNow) RxD_state <= 4'b0000;  // stop bit
	default: RxD_state <= 4'b0000;
endcase

always @(posedge clk)
if(sampleNow && RxD_state[3]) RxD_data <= {RxD_bit, RxD_data[7:1]};

//reg RxD_data_error = 0;
always @(posedge clk)
begin
	RxD_data_ready <= (sampleNow && RxD_state==4'b0010 && RxD_bit);  // make sure a stop bit is received
	//RxD_data_error <= (sampleNow && RxD_state==4'b0010 && ~RxD_bit);  // error if a stop bit is not received
end

`ifdef SIMULATION
assign RxD_idle = 0;
`else
reg [l2o+1:0] GapCnt = 0;
always @(posedge clk) if (RxD_state!=0) GapCnt<=0; else if(OversamplingTick & ~GapCnt[log2(Oversampling)+1]) GapCnt <= GapCnt + 1'h1;
assign RxD_idle = GapCnt[l2o+1];
always @(posedge clk) RxD_endofpacket <= OversamplingTick & ~GapCnt[l2o+1] & &GapCnt[l2o:0];
`endif

endmodule


////////////////////////////////////////////////////////
// dummy module used to be able to raise an assertion in Verilog
module ASSERTION_ERROR();
endmodule


////////////////////////////////////////////////////////
module BaudTickGen(
	input clk, enable,
	output tick  // generate a tick at the specified baud rate * oversampling
);
parameter ClkFrequency = 25000000;
parameter Baud = 115200;
parameter Oversampling = 1;

function integer log2(input integer v); begin log2=0; while(v>>log2) log2=log2+1; end endfunction
localparam AccWidth = log2(ClkFrequency/Baud)+8;  // +/- 2% max timing error over a byte
reg [AccWidth:0] Acc = 0;
localparam ShiftLimiter = log2(Baud*Oversampling >> (31-AccWidth));  // this makes sure Inc calculation doesn't overflow
localparam Inc = ((Baud*Oversampling << (AccWidth-ShiftLimiter))+(ClkFrequency>>(ShiftLimiter+1)))/(ClkFrequency>>ShiftLimiter);
always @(posedge clk) if(enable) Acc <= Acc[AccWidth-1:0] + Inc[AccWidth:0]; else Acc <= Inc[AccWidth:0];
assign tick = Acc[AccWidth];
endmodule


////////////////////////////////////////////////////////





/*

uart2bus32 uart2bus32(
.clk( ) ,
.rst( ) ,

.uart_in_u8( ) ,
.uart_in_valid( ) ,

.uart_out_u8( ) ,
.uart_out_valid( ) ,
.uart_out_busy( ) ,

.addr ( ) ,
.wr_u32( ) ,
.wr_vaild( ) ,
.wr_ready( ) ,
.wr_err( ) ,

.rd_addr_valid ( ) ,
.rd_done ( ) ,
.rd_err( ) ,
.rd_u32 ( ) 
);

*/

module uart2bus32(
input clk,rst,

input [7:0]  uart_in_u8,
input uart_in_valid,

output reg [31:0]  uart_out_u8,
output reg uart_out_valid,
input uart_out_busy,


output reg [31:0] addr ,
output reg [31:0]  wr_u32,
output reg wr_vaild,
input wr_ready,wr_err,

output reg  rd_addr_valid ,
input rd_done ,rd_err,
input[31:0]  rd_u32 ,
output reg [7:0]  st 
);

reg wr_err_r ; always@(posedge clk) if (wr_ready)wr_err_r <= wr_err ; 

function [7:0] chksum_u32;input [31:0] u ;begin chksum_u32 =  u[31:24] + u[23:16] +u[15:8] + u[7:0]  ; end endfunction 
 
reg [7:0]addr_chksum ;
reg [3:0] c;
reg [7:0] delay ;
reg [31:0]rd_u32_r;
reg [7:0] rd_u32_chksum;always @(posedge clk) addr_chksum <=chksum_u32( addr); 
reg [7:0] wr_u32_chksum ;always@(posedge clk )wr_u32_chksum <= chksum_u32(wr_u32) + addr_chksum ;

always @(posedge clk) case (st)  44:delay <= delay+1;default delay<=0;endcase 
reg [7:0] cmd ; always@(posedge clk) if (st==12) cmd<=uart_in_u8 ;  

always @(posedge clk) if (rst) st<=5;else case(st)
0   :  st <= 5 ;
5   :  st <= 10 ;
10 :  if (uart_in_valid) st<= (uart_in_u8 ==  'h55 ) ?(st+1): 10;
11 :  if (uart_in_valid) st<= (uart_in_u8 ==  'haa ) ?(st+1): 10;
12 :  if (uart_in_valid) case (uart_in_u8)3,5:st<=30;default st<=10;endcase 

30,31,32,33:if (uart_in_valid) st<= st+1;
34:if (cmd ==3 ) st<=st+1;else st<=50;
35:if (uart_in_valid)  st<=( addr_chksum == uart_in_u8 ) ? 40: 10;
40:st<=st+1;// read function 
41:if ( rd_done ) st<=st+1; 
42:if (uart_out_busy==0) st<=st+1;
43:st<=st+1; // do write 
44:if (delay==10)  st<=st+1;
45:st<=st+1; 
46:if (c!=5) st<=42;else st<=st+1;//c++
47:st<=st+1;
48:st<= 10;   

50,51,52,53:if (uart_in_valid) st<=st+1;
54: if(uart_in_valid) st<=(wr_u32_chksum==uart_in_u8) ? 55 : 10;
55: st<=st+1;// set as valid
56: if ( wr_ready ) st<=st+1;
57: st<=st+1;
58: if ( uart_out_busy ==0)  st<=st+1; 
59: st<=10;

default st<=0;endcase 

always @(*) wr_vaild = st== 55 ;
always @(posedge clk) if (st==30)  addr[31:24]    <= uart_in_u8;
always @(posedge clk) if (st==31)  addr[23:16]    <= uart_in_u8;
always @(posedge clk) if (st==32)  addr[15:8]     <= uart_in_u8;
always @(posedge clk) if (st==33)  addr[7:0]      <= uart_in_u8;

always @(posedge clk) if (st==50)  wr_u32[31:24] <= uart_in_u8;
always @(posedge clk) if (st==51)  wr_u32[23:16] <= uart_in_u8;
always @(posedge clk) if (st==52)  wr_u32[15:8]  <= uart_in_u8;
always @(posedge clk) if (st==53)  wr_u32[7:0]   <= uart_in_u8;
 
always @(*)rd_addr_valid= st==40 ;

always @(posedge clk) if ( rd_done )rd_u32_r  <= rd_u32 ;
reg rd_err_r ;  always @(posedge clk) if ( rd_done)rd_err_r  <= rd_err ;

always @(posedge clk)rd_u32_chksum  <=chksum_u32( rd_u32_r) + {7'b0,rd_err_r}; 
always @(posedge clk)case (st) 40:c<=0;46:c<=c+1;default c<=c;endcase
always @(posedge clk)uart_out_valid <=  (st==43)||(st==59) ;

always @(posedge clk)if (st==43)case (c) 
0 : uart_out_u8 <=  rd_u32_r [31:24] ; 
1 : uart_out_u8 <=  rd_u32_r [23:16] ;
2 : uart_out_u8 <=  rd_u32_r [15:8] ;
3 : uart_out_u8 <=  rd_u32_r [7:0] ;
5 : uart_out_u8 <=  rd_u32_chksum ;
4 : uart_out_u8 <= {7'b0,rd_err_r};
endcase else if (st==59)  uart_out_u8<={7'b0,wr_err_r}; else uart_out_u8 <= 0 ;

endmodule 


///////////////////////////////////////






/*

 if_uart2bus32   if_uart2bus32(
.clk( ) ,
.rst( ),
.RxD( ),
.TxD( ),

.addr( ) ,           //32
.wr_u32( ),          //32
.wr_vaild( ),        //1
.wr_ready( ),        //1
.wr_err( ),          //1
.rd_addr_valid( ) ,  //1
.rd_done( ) ,        //1
.rd_err( ),          //1
.rd_u32 ( ),          //32
.st( )                //8
);

*/

module  if_uart2bus32(
input clk,rst,RxD,
output TxD,

output [31:0] addr ,
output [31:0]  wr_u32,
output wr_vaild,
input wr_ready,wr_err,

output  rd_addr_valid ,
input rd_done ,rd_err,
input[31:0]  rd_u32 ,
output   [7:0] st ,

output RxD_data_ready,
output [7:0] RxD_data
);
wire TxD_start,TxD_busy;
wire [7:0]  TxD_data  ;
async_transmitter  async_transmitter(
	.clk( clk ) ,
	.TxD_start( TxD_start ) ,
	.TxD_data( TxD_data  ) ,
	.TxD( TxD  ) ,
	.TxD_busy( TxD_busy ) 
);

async_receiver   async_receiver(
	.clk( clk ) ,
	.RxD( RxD  ) ,
	.RxD_data_ready( RxD_data_ready ) , 
	.RxD_data ( RxD_data ) 
);

uart2bus32 uart2bus32(
.clk( clk  ) ,
.rst( rst  ) ,

.uart_in_u8( RxD_data ) ,
.uart_in_valid(RxD_data_ready  ) ,

.uart_out_u8( TxD_data ) ,
.uart_out_valid(TxD_start ) ,
.uart_out_busy( TxD_busy ) ,

.addr ( addr   ) ,
.wr_u32(wr_u32 ) ,
.wr_vaild(wr_vaild ) ,
.wr_ready(wr_ready ) ,
.wr_err( wr_err) ,

.rd_addr_valid (rd_addr_valid  ) ,
.rd_done (rd_done  ) ,
.rd_err( rd_err) ,
.rd_u32 ( rd_u32 ),
.st(st)
);

            
endmodule 








 