
/*

 fsm_sd_chk  fsm_sd_chk (
 .clk( clk ) , 
 .rst( rst ) ,
 .start( start ) ,
 .sd_init_done(  sd_init_done),

 .sd_sec_read(sd_sec_read ),
 .sd_sec_read_addr( sd_sec_read_addr ),
 .sd_sec_read_data( sd_sec_read_data ),
 .sd_sec_read_data_valid(  sd_sec_read_data_valid),
 .sd_sec_read_end(sd_sec_read_end),
	
 .sd_sec_write(  sd_sec_write),
 .sd_sec_write_addr(sd_sec_write_addr  ),
 .sd_sec_write_data(  sd_sec_write_data),
 .sd_sec_write_data_req(sd_sec_write_data_req  ),
 .sd_sec_write_end(sd_sec_write_end  ) ,	
 .chk_err( chk_err ),
 .chk_done( chk_done )
);

*/

module fsm_sd_chk (
	input clk , rst ,start ,
	input      sd_init_done,

	output reg             sd_sec_read,
	output reg [31:0]      sd_sec_read_addr,
	input [7:0]      sd_sec_read_data,
	input            sd_sec_read_data_valid,
	input            sd_sec_read_end,
	
	output reg            sd_sec_write,
	output reg [31:0]      sd_sec_write_addr,
	output reg [7:0]       sd_sec_write_data,
	input            sd_sec_write_data_req,
	input            sd_sec_write_end ,	
	output  reg chk_err,chk_done,time_out 
);


reg [7:0]  st  ;reg err = 0 ; 

always @(posedge clk) if (rst)  st<=0 ;else 
case (st)
0:    st <= 1;   
1:  if (sd_init_done)st<=2;
2:  st<=3;
3:  if (sd_sec_write_end) st<=4;
4:  if (sd_sec_read_end) st<=5;
5:  st<=6;
6:  if (err)st<=10;else st<= 7;
7:  st<=20; 
10: st<=20;
20: st<=21;
21: if (start) st<=2;
default st<=0; 
endcase 

always @(posedge clk)   if (st==3)    sd_sec_write <= ~sd_sec_write_end ; else sd_sec_write<=0;
always @(posedge clk)   if (st==4)    sd_sec_read <= ~sd_sec_read_end ; else sd_sec_read<=0;

reg [7:0] wr_data , rd_data ; 
reg [7:0]  start_value ;

always@(posedge clk)if (st==0) start_value<=0;else  if(st==20) start_value<=1+start_value ; 
always@(posedge clk ) if (st==2) wr_data <= start_value ;else if (sd_sec_write_data_req)wr_data<=1+wr_data;
always@(posedge clk ) if (st==2) rd_data <= start_value ;else if (sd_sec_read_data_valid)rd_data<=1+rd_data;
always@(posedge clk ) if (st==6)chk_err<=err;

wire  [31:0]  sec_addr  =  start_value ;

always@(posedge clk)begin 
sd_sec_read_addr <= sec_addr ;
sd_sec_write_addr <= sec_addr;
end 

always@*  sd_sec_write_data = wr_data ;

always@(posedge clk) if (st==2)chk_done <=0;else if ( st==20 ) chk_done <= 1 ;

always@(posedge clk) if (st==2)err<=0;else  if ( ( sd_sec_read_data_valid==1 ) && (sd_sec_read_data != rd_data ) ) err <= 1;

reg [31:0]c ;
always@(posedge clk)if (st==0 || st ==20) c<=0;else if (c[26]==0)c<=1+c;
always@(posedge clk) time_out<= c[26];

endmodule 




