
`timescale 1 ns / 1 ps

	module ms5611_man_v1_0_S00_AXI #
	(
		// Users to add parameters here

		// User parameters ends
		// Do not modify the parameters beyond this line

		// Width of S_AXI data bus
		parameter integer C_S_AXI_DATA_WIDTH	= 32,
		// Width of S_AXI address bus
		parameter integer C_S_AXI_ADDR_WIDTH	= 5
	)
	(
		// Users to add ports here

        input MS5611_MI,
        output     MS5611_MO,MS5611_SCK,MS5611_CSN,
		// User ports ends
		// Do not modify the ports beyond this line

		// Global Clock Signal
		input wire  S_AXI_ACLK,
		// Global Reset Signal. This Signal is Active LOW
		input wire  S_AXI_ARESETN,
		// Write address (issued by master, acceped by Slave)
		input wire [C_S_AXI_ADDR_WIDTH-1 : 0] S_AXI_AWADDR,
		// Write channel Protection type. This signal indicates the
    		// privilege and security level of the transaction, and whether
    		// the transaction is a data access or an instruction access.
		input wire [2 : 0] S_AXI_AWPROT,
		// Write address valid. This signal indicates that the master signaling
    		// valid write address and control information.
		input wire  S_AXI_AWVALID,
		// Write address ready. This signal indicates that the slave is ready
    		// to accept an address and associated control signals.
		output wire  S_AXI_AWREADY,
		// Write data (issued by master, acceped by Slave) 
		input wire [C_S_AXI_DATA_WIDTH-1 : 0] S_AXI_WDATA,
		// Write strobes. This signal indicates which byte lanes hold
    		// valid data. There is one write strobe bit for each eight
    		// bits of the write data bus.    
		input wire [(C_S_AXI_DATA_WIDTH/8)-1 : 0] S_AXI_WSTRB,
		// Write valid. This signal indicates that valid write
    		// data and strobes are available.
		input wire  S_AXI_WVALID,
		// Write ready. This signal indicates that the slave
    		// can accept the write data.
		output wire  S_AXI_WREADY,
		// Write response. This signal indicates the status
    		// of the write transaction.
		output wire [1 : 0] S_AXI_BRESP,
		// Write response valid. This signal indicates that the channel
    		// is signaling a valid write response.
		output wire  S_AXI_BVALID,
		// Response ready. This signal indicates that the master
    		// can accept a write response.
		input wire  S_AXI_BREADY,
		// Read address (issued by master, acceped by Slave)
		input wire [C_S_AXI_ADDR_WIDTH-1 : 0] S_AXI_ARADDR,
		// Protection type. This signal indicates the privilege
    		// and security level of the transaction, and whether the
    		// transaction is a data access or an instruction access.
		input wire [2 : 0] S_AXI_ARPROT,
		// Read address valid. This signal indicates that the channel
    		// is signaling valid read address and control information.
		input wire  S_AXI_ARVALID,
		// Read address ready. This signal indicates that the slave is
    		// ready to accept an address and associated control signals.
		output wire  S_AXI_ARREADY,
		// Read data (issued by slave)
		output wire [C_S_AXI_DATA_WIDTH-1 : 0] S_AXI_RDATA,
		// Read response. This signal indicates the status of the
    		// read transfer.
		output wire [1 : 0] S_AXI_RRESP,
		// Read valid. This signal indicates that the channel is
    		// signaling the required read data.
		output wire  S_AXI_RVALID,
		// Read ready. This signal indicates that the master can
    		// accept the read data and response information.
		input wire  S_AXI_RREADY
	);

	// AXI4LITE signals
	reg [C_S_AXI_ADDR_WIDTH-1 : 0] 	axi_awaddr;
	reg  	axi_awready;
	reg  	axi_wready;
	reg [1 : 0] 	axi_bresp;
	reg  	axi_bvalid;
	reg [C_S_AXI_ADDR_WIDTH-1 : 0] 	axi_araddr;
	reg  	axi_arready;
	reg [C_S_AXI_DATA_WIDTH-1 : 0] 	axi_rdata;
	reg [1 : 0] 	axi_rresp;
	reg  	axi_rvalid;

	// Example-specific design signals
	// local parameter for addressing 32 bit / 64 bit C_S_AXI_DATA_WIDTH
	// ADDR_LSB is used for addressing 32/64 bit registers/memories
	// ADDR_LSB = 2 for 32 bits (n downto 2)
	// ADDR_LSB = 3 for 64 bits (n downto 3)
	localparam integer ADDR_LSB = (C_S_AXI_DATA_WIDTH/32) + 1;
	localparam integer OPT_MEM_ADDR_BITS = 2;
	//----------------------------------------------
	//-- Signals for user logic register space example
	//------------------------------------------------
	//-- Number of Slave Registers 8
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg0;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg1;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg2;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg3;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg4;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg5;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg6;
	reg [C_S_AXI_DATA_WIDTH-1:0]	slv_reg7;
	wire	 slv_reg_rden;
	wire	 slv_reg_wren;
	reg [C_S_AXI_DATA_WIDTH-1:0]	 reg_data_out;
	integer	 byte_index;
	reg	 aw_en;

	// I/O Connections assignments

	assign S_AXI_AWREADY	= axi_awready;
	assign S_AXI_WREADY	= axi_wready;
	assign S_AXI_BRESP	= axi_bresp;
	assign S_AXI_BVALID	= axi_bvalid;
	assign S_AXI_ARREADY	= axi_arready;
	assign S_AXI_RDATA	= axi_rdata;
	assign S_AXI_RRESP	= axi_rresp;
	assign S_AXI_RVALID	= axi_rvalid;
	// Implement axi_awready generation
	// axi_awready is asserted for one S_AXI_ACLK clock cycle when both
	// S_AXI_AWVALID and S_AXI_WVALID are asserted. axi_awready is
	// de-asserted when reset is low.

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_awready <= 1'b0;
	      aw_en <= 1'b1;
	    end 
	  else
	    begin    
	      if (~axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en)
	        begin
	          // slave is ready to accept write address when 
	          // there is a valid write address and write data
	          // on the write address and data bus. This design 
	          // expects no outstanding transactions. 
	          axi_awready <= 1'b1;
	          aw_en <= 1'b0;
	        end
	        else if (S_AXI_BREADY && axi_bvalid)
	            begin
	              aw_en <= 1'b1;
	              axi_awready <= 1'b0;
	            end
	      else           
	        begin
	          axi_awready <= 1'b0;
	        end
	    end 
	end       

	// Implement axi_awaddr latching
	// This process is used to latch the address when both 
	// S_AXI_AWVALID and S_AXI_WVALID are valid. 

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_awaddr <= 0;
	    end 
	  else
	    begin    
	      if (~axi_awready && S_AXI_AWVALID && S_AXI_WVALID && aw_en)
	        begin
	          // Write Address latching 
	          axi_awaddr <= S_AXI_AWADDR;
	        end
	    end 
	end       

	// Implement axi_wready generation
	// axi_wready is asserted for one S_AXI_ACLK clock cycle when both
	// S_AXI_AWVALID and S_AXI_WVALID are asserted. axi_wready is 
	// de-asserted when reset is low. 

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_wready <= 1'b0;
	    end 
	  else
	    begin    
	      if (~axi_wready && S_AXI_WVALID && S_AXI_AWVALID && aw_en )
	        begin
	          // slave is ready to accept write data when 
	          // there is a valid write address and write data
	          // on the write address and data bus. This design 
	          // expects no outstanding transactions. 
	          axi_wready <= 1'b1;
	        end
	      else
	        begin
	          axi_wready <= 1'b0;
	        end
	    end 
	end       

	// Implement memory mapped register select and write logic generation
	// The write data is accepted and written to memory mapped registers when
	// axi_awready, S_AXI_WVALID, axi_wready and S_AXI_WVALID are asserted. Write strobes are used to
	// select byte enables of slave registers while writing.
	// These registers are cleared when reset (active low) is applied.
	// Slave register write enable is asserted when valid address and data are available
	// and the slave is ready to accept the write address and write data.
	assign slv_reg_wren = axi_wready && S_AXI_WVALID && axi_awready && S_AXI_AWVALID;

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      slv_reg0 <= 0;
	      slv_reg1 <= 0;
	      slv_reg2 <= 0;
	      slv_reg3 <= 0;
	      slv_reg4 <= 0;
	      slv_reg5 <= 0;
	      slv_reg6 <= 0;
	      slv_reg7 <= 0;
	    end 
	  else begin
	    if (slv_reg_wren)
	      begin
	        case ( axi_awaddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB] )
	          3'h0:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 0
	                slv_reg0[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h1:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 1
	                slv_reg1[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h2:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 2
	                slv_reg2[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h3:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 3
	                slv_reg3[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h4:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 4
	                slv_reg4[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h5:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 5
	                slv_reg5[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h6:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 6
	                slv_reg6[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          3'h7:
	            for ( byte_index = 0; byte_index <= (C_S_AXI_DATA_WIDTH/8)-1; byte_index = byte_index+1 )
	              if ( S_AXI_WSTRB[byte_index] == 1 ) begin
	                // Respective byte enables are asserted as per write strobes 
	                // Slave register 7
	                slv_reg7[(byte_index*8) +: 8] <= S_AXI_WDATA[(byte_index*8) +: 8];
	              end  
	          default : begin
	                      slv_reg0 <= slv_reg0;
	                      slv_reg1 <= slv_reg1;
	                      slv_reg2 <= slv_reg2;
	                      slv_reg3 <= slv_reg3;
	                      slv_reg4 <= slv_reg4;
	                      slv_reg5 <= slv_reg5;
	                      slv_reg6 <= slv_reg6;
	                      slv_reg7 <= slv_reg7;
	                    end
	        endcase
	      end
	  end
	end    

	// Implement write response logic generation
	// The write response and response valid signals are asserted by the slave 
	// when axi_wready, S_AXI_WVALID, axi_wready and S_AXI_WVALID are asserted.  
	// This marks the acceptance of address and indicates the status of 
	// write transaction.

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_bvalid  <= 0;
	      axi_bresp   <= 2'b0;
	    end 
	  else
	    begin    
	      if (axi_awready && S_AXI_AWVALID && ~axi_bvalid && axi_wready && S_AXI_WVALID)
	        begin
	          // indicates a valid write response is available
	          axi_bvalid <= 1'b1;
	          axi_bresp  <= 2'b0; // 'OKAY' response 
	        end                   // work error responses in future
	      else
	        begin
	          if (S_AXI_BREADY && axi_bvalid) 
	            //check if bready is asserted while bvalid is high) 
	            //(there is a possibility that bready is always asserted high)   
	            begin
	              axi_bvalid <= 1'b0; 
	            end  
	        end
	    end
	end   

	// Implement axi_arready generation
	// axi_arready is asserted for one S_AXI_ACLK clock cycle when
	// S_AXI_ARVALID is asserted. axi_awready is 
	// de-asserted when reset (active low) is asserted. 
	// The read address is also latched when S_AXI_ARVALID is 
	// asserted. axi_araddr is reset to zero on reset assertion.

	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_arready <= 1'b0;
	      axi_araddr  <= 32'b0;
	    end 
	  else
	    begin    
	      if (~axi_arready && S_AXI_ARVALID)
	        begin
	          // indicates that the slave has acceped the valid read address
	          axi_arready <= 1'b1;
	          // Read address latching
	          axi_araddr  <= S_AXI_ARADDR;
	        end
	      else
	        begin
	          axi_arready <= 1'b0;
	        end
	    end 
	end       

	// Implement axi_arvalid generation
	// axi_rvalid is asserted for one S_AXI_ACLK clock cycle when both 
	// S_AXI_ARVALID and axi_arready are asserted. The slave registers 
	// data are available on the axi_rdata bus at this instance. The 
	// assertion of axi_rvalid marks the validity of read data on the 
	// bus and axi_rresp indicates the status of read transaction.axi_rvalid 
	// is deasserted on reset (active low). axi_rresp and axi_rdata are 
	// cleared to zero on reset (active low).  
	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_rvalid <= 0;
	      axi_rresp  <= 0;
	    end 
	  else
	    begin    
	      if (axi_arready && S_AXI_ARVALID && ~axi_rvalid)
	        begin
	          // Valid read data is available at the read data bus
	          axi_rvalid <= 1'b1;
	          axi_rresp  <= 2'b0; // 'OKAY' response
	        end   
	      else if (axi_rvalid && S_AXI_RREADY)
	        begin
	          // Read data is accepted by the master
	          axi_rvalid <= 1'b0;
	        end                
	    end
	end    
wire [31:0]ms5611_q ;
	// Implement memory mapped register select and read logic generation
	// Slave register read enable is asserted when valid address is available
	// and the slave is ready to accept the read address.
	assign slv_reg_rden = axi_arready & S_AXI_ARVALID & ~axi_rvalid;
	wire rd_fifo = slv_reg_rden == 1 && axi_araddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB]==1 ;
	wire fifo_empty,fifo_full ;
wire [5:0] fifo_cntr ;
	always @(*)
	begin
	      // Address decoding for reading registers
	      case ( axi_araddr[ADDR_LSB+OPT_MEM_ADDR_BITS:ADDR_LSB] )
	        3'h0   : reg_data_out <= slv_reg0;
	        3'h1   : reg_data_out <= ms5611_q;
	        3'h2   : reg_data_out <= { fifo_empty,fifo_full,14'b0,10'b0 ,fifo_cntr[5:0] };
	        3'h3   : reg_data_out <= slv_reg3;//cnvt_d1
	        3'h4   : reg_data_out <= slv_reg4;//cnvt_d2
	        3'h5   : reg_data_out <= slv_reg5 ;// 32'h5555aaaa;
	        3'h6   : reg_data_out <=  slv_reg6;
	        3'h7   : reg_data_out <= slv_reg7;
	        default : reg_data_out <= 0;
	      endcase
	end

	// Output register or memory read data
	always @( posedge S_AXI_ACLK )
	begin
	  if ( S_AXI_ARESETN == 1'b0 )
	    begin
	      axi_rdata  <= 0;
	    end 
	  else
	    begin    
	      // When there is a valid read address (S_AXI_ARVALID) with 
	      // acceptance of read address by the slave (axi_arready), 
	      // output the read dada 
	      if (slv_reg_rden)
	        begin
	          axi_rdata <= reg_data_out;     // register read data
	        end   
	    end
	end    

	// Add user logic here 

wire [31:0]Q;
wire Q_WR;
ms5611_man ms5611_man(
.clk( S_AXI_ACLK ) ,
.rst(~S_AXI_ARESETN ) ,
.CSN( MS5611_CSN) ,
.SCK( MS5611_SCK) ,
.MO( MS5611_MO) ,
.MI( MS5611_MI) ,
.CNVT_D1(slv_reg3[7:0]) ,
.CNVT_D2(slv_reg4[7:0]) ,
.Q( Q ) ,
.Q_WR( Q_WR )  ,
.start_rd_u24( fifo_empty )   
);

 sc_fifo #(.AW(5),.DW(32))sc_fifo(
.clk( S_AXI_ACLK ),
.rst( ~S_AXI_ARESETN  ),
.din( Q ),
.wr( Q_WR ),
.full( fifo_full ),
.dout(),
.rd( rd_fifo ),
.empty( fifo_empty ),
.fwft_dout( ms5611_q ),
.fifo_cntr( fifo_cntr) 
);
endmodule












/*

module tb;
reg clk=0,rst=0 ;
wire MO,SCK,CSN;
wire MIr=1;
wire [31:0] Q;
wire Q_WR;
wire  start_rd_u24 = 1 ;
always #5 clk = ~clk;

initial begin 
$dumpfile ("vcd.vcd");
$dumpvars (0,tb);
end

ms5611_man ms5611_man(
.clk( clk ) ,
.rst(rst ) ,
.CSN( CSN) ,
.SCK( SCK) ,
.MO( MO) ,
.MIr( MIr) ,
.CNVT_D1( 'H48 ) ,
.CNVT_D2( 'H58 ) ,
.Q( Q ) ,
.Q_WR( Q_WR )  ,
.start_rd_u24(start_rd_u24 )   
);

endmodule 

*/



/*
ms5611_man ms5611_man(
.clk( ) ,
.rst( ) ,
.CSN( ) ,
.SCK( ) ,
.MO( ) ,
.MIr( ) ,
.CNVT_D1( ) ,
.CNVT_D2( ) ,
.Q( ) ,
.Q_WR( )  ,
.start_rd_u24( )   
);
*/

module ms5611_man(
input clk,rst,// clock and reset
output reg CSN,SCK,MO,
input MI,// interface to the MS5611
input [7:0] CNVT_D1,// command
input [7:0] CNVT_D2,// command
output reg  [31:0]  Q,// result
output reg Q_WR ,//  result valid strobe, one cycle
input start_rd_u24   //  start one reading; two 24-bit values are read,
);
reg [15:0]  st  =  0 ;
reg [7:0] A;
reg [15:0]  RET_ST ;
reg [23:0] R;
reg q_valid , q_validr ;
reg  [31:0] q ; 
reg [7:0] CNVT_D2r;
reg [7:0] CNVT_D1r; 
reg MIr ;always@(posedge clk)MIr <= MI ;
always@(posedge clk)if (start_rd_u24==1 &&  st == 30) begin
 CNVT_D2r <= CNVT_D2 ; 
CNVT_D1r  <= CNVT_D1 ;
end 

//parameter CVT_D1 = 'H48 ;
//parameter CVT_D2 = 'H58 ;

localparam 	ISSUE_CMD =  100 ;
localparam 	RD_U16    =  200 ;
localparam	RD_U24    =  300 ; 

always @(posedge clk ) q_validr <= q_valid ;
always @(posedge clk ) Q_WR <= {q_validr,q_valid} == 2'b01 ; 
always @(posedge clk ) Q <= q ; 

reg [8:0] d = 0 ; always @(posedge clk )d<=d+1;
 

always @ (posedge clk) if (rst) st<=0; else if (d==0) 
case (st)
0: st<=1;
1: begin CSN <=1 ;SCK<=0; st<=10;end 
10: begin A[7:0]<='H1E; RET_ST<=st+1;st<= ISSUE_CMD ;end 
11: st<=st+1; ///reset 

12: begin A[7:0] <= 'HA2+'h0 ; RET_ST<=st+1;st<= RD_U16 ;  end 
13: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
14: begin q_valid<=0;  st<=st+1 ;end //read c0

15: begin A[7:0] <= 'HA2+'h2 ; RET_ST<=st+1;st<= RD_U16 ;  end 
16: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
17: begin q_valid<=0;  st<=st+1;end  //read c1
///STOP HERE 
18: begin A[7:0] <= 'HA2+'h4 ; RET_ST<=st+1;st<= RD_U16 ;  end 
19: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
20: begin q_valid<=0;  st<=st+1; end //read c2

21: begin A[7:0] <= 'HA2+'h6 ; RET_ST<=st+1;st<= RD_U16 ;  end 
22: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
23: begin q_valid<=0;  st<=st+1; end //read c3

24: begin A[7:0] <= 'HA2+'h8 ; RET_ST<=st+1;st<= RD_U16 ;  end 
25: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
26: begin q_valid<=0;  st<=st+1; end //read c4

27: begin A[7:0] <= 'HA2+'ha; RET_ST<=st+1;st<= RD_U16 ;  end 
28: begin q <= {8'h0,R[15:0]} ;q_valid<=1; st<=st+1 ;end 
29: begin q_valid<=0;  st<=st+1; end //read c5
  
30: if (start_rd_u24) st<=31;
 
31: begin A[7:0]<=CNVT_D1r; RET_ST<=st+1;st<= ISSUE_CMD ;end 
32: st<=st+1;
33: begin RET_ST<=st+1; st<=RD_U24;end 
34: begin q <= {8'h0,R[23:0]} ;q_valid<=1; st<=st+1 ;end 
35: begin q_valid<=0;  st<=st+1 ;end 

36: begin A[7:0]<=CNVT_D2r; RET_ST<=st+1;st<= ISSUE_CMD ;end 
37: st<=st+1;
38: begin RET_ST<=st+1; st<=RD_U24;end 
39: begin q <= {8'h0,R[23:0]} ;q_valid<=1; st<=st+1 ;end 
40: begin q_valid<=0;  st<=st+1 ;end 
41: begin  st<= 30;  end 


ISSUE_CMD + 0  : begin  CSN<=0; SCK<=0;MO<=A[7];st<=st+1;end
ISSUE_CMD + 1  : begin  CSN<=0; SCK<=1;MO<=A[7];st<=st+1;end
ISSUE_CMD + 2  : begin  CSN<=0; SCK<=0;MO<=A[6];st<=st+1;end
ISSUE_CMD + 3  : begin  CSN<=0; SCK<=1;MO<=A[6];st<=st+1;end
ISSUE_CMD + 4  : begin  CSN<=0; SCK<=0;MO<=A[5];st<=st+1;end
ISSUE_CMD + 5  : begin  CSN<=0; SCK<=1;MO<=A[5];st<=st+1;end
ISSUE_CMD + 6  : begin  CSN<=0; SCK<=0;MO<=A[4];st<=st+1;end
ISSUE_CMD + 7  : begin  CSN<=0; SCK<=1;MO<=A[4];st<=st+1;end
ISSUE_CMD + 8  : begin  CSN<=0; SCK<=0;MO<=A[3];st<=st+1;end
ISSUE_CMD + 9  : begin  CSN<=0; SCK<=1;MO<=A[3];st<=st+1;end
ISSUE_CMD + 10 : begin  CSN<=0; SCK<=0;MO<=A[2];st<=st+1;end
ISSUE_CMD + 11 : begin  CSN<=0; SCK<=1;MO<=A[2];st<=st+1;end
ISSUE_CMD + 12 : begin  CSN<=0; SCK<=0;MO<=A[1];st<=st+1;end
ISSUE_CMD + 13 : begin  CSN<=0; SCK<=1;MO<=A[1];st<=st+1;end
ISSUE_CMD + 14 : begin  CSN<=0; SCK<=0;MO<=A[0];st<=st+1;end
ISSUE_CMD + 15 : begin  CSN<=0; SCK<=1;MO<=A[0];st<=st+1;end
ISSUE_CMD + 16 : begin  CSN<=0; SCK<=0;if (MIr)st<=st+1;end
ISSUE_CMD + 17 : st<=st+1;
ISSUE_CMD + 18 : st<=st+1;
ISSUE_CMD + 19 : begin CSN<=1; st<=st+1;end 
ISSUE_CMD + 20 : st<=st+1;
ISSUE_CMD + 21 : st <= RET_ST; 

 
 
RD_U16 + 0  : begin  CSN<=0; SCK<=0;MO<=A[7];st<=st+1;end
RD_U16 + 1  : begin  CSN<=0; SCK<=1;MO<=A[7];st<=st+1;end
RD_U16 + 2  : begin  CSN<=0; SCK<=0;MO<=A[6];st<=st+1;end
RD_U16 + 3  : begin  CSN<=0; SCK<=1;MO<=A[6];st<=st+1;end
RD_U16 + 4  : begin  CSN<=0; SCK<=0;MO<=A[5];st<=st+1;end
RD_U16 + 5  : begin  CSN<=0; SCK<=1;MO<=A[5];st<=st+1;end
RD_U16 + 6  : begin  CSN<=0; SCK<=0;MO<=A[4];st<=st+1;end
RD_U16 + 7  : begin  CSN<=0; SCK<=1;MO<=A[4];st<=st+1;end
RD_U16 + 8  : begin  CSN<=0; SCK<=0;MO<=A[3];st<=st+1;end
RD_U16 + 9  : begin  CSN<=0; SCK<=1;MO<=A[3];st<=st+1;end
RD_U16 + 10 : begin  CSN<=0; SCK<=0;MO<=A[2];st<=st+1;end
RD_U16 + 11 : begin  CSN<=0; SCK<=1;MO<=A[2];st<=st+1;end
RD_U16 + 12 : begin  CSN<=0; SCK<=0;MO<=A[1];st<=st+1;end
RD_U16 + 13 : begin  CSN<=0; SCK<=1;MO<=A[1];st<=st+1;end
RD_U16 + 14 : begin  CSN<=0; SCK<=0;MO<=A[0];st<=st+1;end
RD_U16 + 15 : begin  CSN<=0; SCK<=1;MO<=A[0];st<=st+1;end

RD_U16 + 16 : begin  CSN<=0; SCK<=0;R[7+8]<=MIr; st<=st+1;MO<=0;end
RD_U16 + 17 : begin  CSN<=0; SCK<=1;R[7+8]<=MIr; st<=st+1;end
RD_U16 + 18 : begin  CSN<=0; SCK<=0;R[6+8]<=MIr; st<=st+1;end
RD_U16 + 19 : begin  CSN<=0; SCK<=1;R[6+8]<=MIr; st<=st+1;end
RD_U16 + 20 : begin  CSN<=0; SCK<=0;R[5+8]<=MIr; st<=st+1;end
RD_U16 + 21 : begin  CSN<=0; SCK<=1;R[5+8]<=MIr; st<=st+1;end
RD_U16 + 22 : begin  CSN<=0; SCK<=0;R[4+8]<=MIr; st<=st+1;end
RD_U16 + 23 : begin  CSN<=0; SCK<=1;R[4+8]<=MIr; st<=st+1;end
RD_U16 + 24 : begin  CSN<=0; SCK<=0;R[3+8]<=MIr; st<=st+1;end
RD_U16 + 25 : begin  CSN<=0; SCK<=1;R[3+8]<=MIr; st<=st+1;end
RD_U16 + 26 : begin  CSN<=0; SCK<=0;R[2+8]<=MIr; st<=st+1;end
RD_U16 + 27 : begin  CSN<=0; SCK<=1;R[2+8]<=MIr; st<=st+1;end
RD_U16 + 28 : begin  CSN<=0; SCK<=0;R[1+8]<=MIr; st<=st+1;end
RD_U16 + 29 : begin  CSN<=0; SCK<=1;R[1+8]<=MIr; st<=st+1;end
RD_U16 + 30 : begin  CSN<=0; SCK<=0;R[0+8]<=MIr; st<=st+1;end
RD_U16 + 31 : begin  CSN<=0; SCK<=1;R[0+8]<=MIr; st<=st+1;end

RD_U16 + 32 : begin  CSN<=0; SCK<=0;R[7]<=MIr; st<=st+1;end
RD_U16 + 33 : begin  CSN<=0; SCK<=1;R[7]<=MIr; st<=st+1;end
RD_U16 + 34 : begin  CSN<=0; SCK<=0;R[6]<=MIr; st<=st+1;end
RD_U16 + 35 : begin  CSN<=0; SCK<=1;R[6]<=MIr; st<=st+1;end
RD_U16 + 36 : begin  CSN<=0; SCK<=0;R[5]<=MIr; st<=st+1;end
RD_U16 + 37 : begin  CSN<=0; SCK<=1;R[5]<=MIr; st<=st+1;end
RD_U16 + 38 : begin  CSN<=0; SCK<=0;R[4]<=MIr; st<=st+1;end
RD_U16 + 39 : begin  CSN<=0; SCK<=1;R[4]<=MIr; st<=st+1;end
RD_U16 + 40 : begin  CSN<=0; SCK<=0;R[3]<=MIr; st<=st+1;end
RD_U16 + 41 : begin  CSN<=0; SCK<=1;R[3]<=MIr; st<=st+1;end
RD_U16 + 42 : begin  CSN<=0; SCK<=0;R[2]<=MIr; st<=st+1;end
RD_U16 + 43 : begin  CSN<=0; SCK<=1;R[2]<=MIr; st<=st+1;end
RD_U16 + 44 : begin  CSN<=0; SCK<=0;R[1]<=MIr; st<=st+1;end
RD_U16 + 45 : begin  CSN<=0; SCK<=1;R[1]<=MIr; st<=st+1;end
RD_U16 + 46 : begin  CSN<=0; SCK<=0;R[0]<=MIr; st<=st+1;end
RD_U16 + 47 : begin  CSN<=0; SCK<=1;R[0]<=MIr; st<=st+1;end

RD_U16 + 48 :  begin SCK<=0;st<=st+1;end 
RD_U16 + 49 :  st<=st+1;
RD_U16 + 50 : begin CSN<=1;st<=st+1;end 
RD_U16 + 51 :  st<=st+1;
RD_U16 + 52 :  st <= RET_ST; 

   
RD_U24 + 0  : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 1  : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 2  : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 3  : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 4  : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 5  : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 6  : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 7  : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 8  : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 9  : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 10 : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 11 : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 12 : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 13 : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end
RD_U24 + 14 : begin  CSN<=0; SCK<=0;MO<=0;st<=st+1;end
RD_U24 + 15 : begin  CSN<=0; SCK<=1;MO<=0;st<=st+1;end

RD_U24 + 16 : begin  CSN<=0; SCK<=0;R[7+8+8]<=MIr; st<=st+1;end
RD_U24 + 17 : begin  CSN<=0; SCK<=1;R[7+8+8]<=MIr; st<=st+1;end
RD_U24 + 18 : begin  CSN<=0; SCK<=0;R[6+8+8]<=MIr; st<=st+1;end
RD_U24 + 19 : begin  CSN<=0; SCK<=1;R[6+8+8]<=MIr; st<=st+1;end
RD_U24 + 20 : begin  CSN<=0; SCK<=0;R[5+8+8]<=MIr; st<=st+1;end
RD_U24 + 21 : begin  CSN<=0; SCK<=1;R[5+8+8]<=MIr; st<=st+1;end
RD_U24 + 22 : begin  CSN<=0; SCK<=0;R[4+8+8]<=MIr; st<=st+1;end
RD_U24 + 23 : begin  CSN<=0; SCK<=1;R[4+8+8]<=MIr; st<=st+1;end
RD_U24 + 24 : begin  CSN<=0; SCK<=0;R[3+8+8]<=MIr; st<=st+1;end
RD_U24 + 25 : begin  CSN<=0; SCK<=1;R[3+8+8]<=MIr; st<=st+1;end
RD_U24 + 26 : begin  CSN<=0; SCK<=0;R[2+8+8]<=MIr; st<=st+1;end
RD_U24 + 27 : begin  CSN<=0; SCK<=1;R[2+8+8]<=MIr; st<=st+1;end
RD_U24 + 28 : begin  CSN<=0; SCK<=0;R[1+8+8]<=MIr; st<=st+1;end
RD_U24 + 29 : begin  CSN<=0; SCK<=1;R[1+8+8]<=MIr; st<=st+1;end
RD_U24 + 30 : begin  CSN<=0; SCK<=0;R[0+8+8]<=MIr; st<=st+1;end
RD_U24 + 31 : begin  CSN<=0; SCK<=1;R[0+8+8]<=MIr; st<=st+1;end

RD_U24 + 32 : begin  CSN<=0; SCK<=0;R[7+8]<=MIr; st<=st+1;end
RD_U24 + 33 : begin  CSN<=0; SCK<=1;R[7+8]<=MIr; st<=st+1;end
RD_U24 + 34 : begin  CSN<=0; SCK<=0;R[6+8]<=MIr; st<=st+1;end
RD_U24 + 35 : begin  CSN<=0; SCK<=1;R[6+8]<=MIr; st<=st+1;end
RD_U24 + 36 : begin  CSN<=0; SCK<=0;R[5+8]<=MIr; st<=st+1;end
RD_U24 + 37 : begin  CSN<=0; SCK<=1;R[5+8]<=MIr; st<=st+1;end
RD_U24 + 38 : begin  CSN<=0; SCK<=0;R[4+8]<=MIr; st<=st+1;end
RD_U24 + 39 : begin  CSN<=0; SCK<=1;R[4+8]<=MIr; st<=st+1;end
RD_U24 + 40 : begin  CSN<=0; SCK<=0;R[3+8]<=MIr; st<=st+1;end
RD_U24 + 41 : begin  CSN<=0; SCK<=1;R[3+8]<=MIr; st<=st+1;end
RD_U24 + 42 : begin  CSN<=0; SCK<=0;R[2+8]<=MIr; st<=st+1;end
RD_U24 + 43 : begin  CSN<=0; SCK<=1;R[2+8]<=MIr; st<=st+1;end
RD_U24 + 44 : begin  CSN<=0; SCK<=0;R[1+8]<=MIr; st<=st+1;end
RD_U24 + 45 : begin  CSN<=0; SCK<=1;R[1+8]<=MIr; st<=st+1;end
RD_U24 + 46 : begin  CSN<=0; SCK<=0;R[0+8]<=MIr; st<=st+1;end
RD_U24 + 47 : begin  CSN<=0; SCK<=1;R[0+8]<=MIr; st<=st+1;end


RD_U24 + 48 : begin  CSN<=0; SCK<=0;R[7]<=MIr; st <= st + 1;end
RD_U24 + 49 : begin  CSN<=0; SCK<=1;R[7]<=MIr; st <= st + 1;end
RD_U24 + 50 : begin  CSN<=0; SCK<=0;R[6]<=MIr; st <= st + 1;end
RD_U24 + 51 : begin  CSN<=0; SCK<=1;R[6]<=MIr; st <= st + 1;end
RD_U24 + 52 : begin  CSN<=0; SCK<=0;R[5]<=MIr; st <= st + 1;end
RD_U24 + 53 : begin  CSN<=0; SCK<=1;R[5]<=MIr; st <= st + 1;end
RD_U24 + 54 : begin  CSN<=0; SCK<=0;R[4]<=MIr; st <= st + 1;end
RD_U24 + 55 : begin  CSN<=0; SCK<=1;R[4]<=MIr; st <= st + 1;end
RD_U24 + 56 : begin  CSN<=0; SCK<=0;R[3]<=MIr; st <= st + 1;end
RD_U24 + 57 : begin  CSN<=0; SCK<=1;R[3]<=MIr; st <= st + 1;end
RD_U24 + 58 : begin  CSN<=0; SCK<=0;R[2]<=MIr; st <= st + 1;end
RD_U24 + 59 : begin  CSN<=0; SCK<=1;R[2]<=MIr; st <= st + 1;end
RD_U24 + 60 : begin  CSN<=0; SCK<=0;R[1]<=MIr; st <= st + 1;end
RD_U24 + 61 : begin  CSN<=0; SCK<=1;R[1]<=MIr; st <= st + 1;end
RD_U24 + 62 : begin  CSN<=0; SCK<=0;R[0]<=MIr; st <= st + 1;end
RD_U24 + 63 : begin  CSN<=0; SCK<=1;R[0]<=MIr; st <= st + 1;end


RD_U24 + 64 : begin SCK<=0;st<=st+1;end
RD_U24 + 65 :  st<=st+1;
RD_U24 + 66 :  begin CSN<=1;st<=st+1;end 
RD_U24 + 67 :  st<=st+1;
RD_U24 + 68 :  st <= RET_ST; 

default st<=0; 
endcase 
  
endmodule 





/*
module sc_fifo#(
.AW(4),
.DW(32)
)(

.clk(),
.rst(),

.din(),
.wr(),
.full(),

.dout(),
.rd(),
.empty(),


.fwft_dout(),
.fifo_cntr() 

);
*/

module sc_fifo#(
        parameter AW = 5 ,
        parameter DW = 64,
        parameter ALMOST_FULL = 10 ,
        parameter ALMOST_EMPTY = 12
    )(
        input clk,rst,
        input [ DW-1:0] din,
        input wr,rd,
        output full,empty,
        output reg  almost_full = 0,
        output reg almost_empty = 1,
        output  reg  [ DW-1:0] dout = 0 ,
        output  reg  [ DW-1:0] fwft_dout,
        output reg [ AW:0] fifo_cntr = 0
    );
    parameter MAX_FIFO_LEN = (1<<AW ) ;
    parameter ALMOST_FULL_LEN  = MAX_FIFO_LEN - 10  ;
    parameter ALMOST_EMPTY_LEN = 5  ;
    reg [ DW-1:0] buff[0:  MAX_FIFO_LEN -1] ;

    integer i ;
    initial begin
        for(i=0;i<MAX_FIFO_LEN; i = 1+i ) begin
            buff[i] = 0; 
        end
    end

    reg [ AW-1:0] wr_ptr =0 , rd_ptr = 0  ;
    assign full  = fifo_cntr == (  MAX_FIFO_LEN   - 2) ;
    assign empty = fifo_cntr == 0 ;
    always @* almost_full <= fifo_cntr > ALMOST_FULL_LEN ;
    always @* almost_empty <= fifo_cntr < ALMOST_EMPTY_LEN ;
    wire valid_rd =  (~empty) & rd ;
    wire valid_wr =   (~full) & wr ;

    //	wire valid_rd =   rd ;
    //  wire valid_wr =    wr ;


    always@(posedge clk) if (rst) wr_ptr <= 0;else if(valid_wr)wr_ptr<=wr_ptr+1;
    always@(posedge clk) if (rst)rd_ptr <= 0 ;else if (valid_rd)rd_ptr <= rd_ptr+1;
    always@(posedge clk)
    casex ({rst,valid_wr,valid_rd})
        3'b1xx : fifo_cntr<=0;
        3'b010 : fifo_cntr<=fifo_cntr+1;
        3'b001 : fifo_cntr<=fifo_cntr-1;
        3'b011 ,3'b000 :fifo_cntr<=fifo_cntr ;
    endcase
    always@(posedge clk) if (valid_wr) buff[wr_ptr] <=din ;
    always@(posedge clk) if (valid_rd) dout <= buff[rd_ptr] ;
    always@(posedge clk)  fwft_dout<= buff[rd_ptr] ;

    ////////////////////////////////////////////////////////////////////
    //
    // Sanity Check
    //

    // synopsys translate_off
    always @(posedge clk)
        if(wr & full)
            $display("%m WARNING: Writing while fifo_sc is FULL (%t)",$time);

    always @(posedge clk)
        if(rd & empty)
            $display("%m WARNING: Reading while fifo_sc is EMPTY (%t)",$time);
    // synopsys translate_on

endmodule 




