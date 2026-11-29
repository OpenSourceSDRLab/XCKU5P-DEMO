`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: OpenSourceSDRLab
// Engineer: 
// 
// Create Date: 2025/11/24 14:16:24
// Design Name: 
// Module Name: fan_pwm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module pwm_ctlr#(
parameter FRQ=20*1000*1000,
parameter PWM_FRQ=25*1000,
parameter OUT_INVERT = 1
)(
input clk,
input [6:0] value,
output reg  pwm  
);
localparam pre_div = FRQ / (PWM_FRQ*100);//25K PWM  
reg [6:0]  valuer ;
always @(posedge clk)if (value>=99) valuer<=99;else if (value<1)valuer<=1;else valuer<=value;
reg [20:0] delay_cntr ;always @ (posedge clk )delay_cntr <= (delay_cntr==(pre_div-1))?0:(delay_cntr +1);
reg [6:0] c;
always @(posedge clk) if (delay_cntr==0) c<=(c>=99)?0:(c+1);
always @(posedge clk) if (c==0)pwm <= ~OUT_INVERT;else if (c==valuer) pwm <=OUT_INVERT;
endmodule
  
  
module fan_cntr#(
parameter FRQ = 20*1000*1000 ,
parameter DIV_PER_SECOND = 10 //100ms 
)(
input clk,
output reg [15:0 ]cntr_res ,
output reg cntr_update,
input fb );
reg [31:0]c ;  wire c_of = c >= ( FRQ  /  (1000 * 1000)  ) ;//a 1 MHz sampling rate is sufficient
reg [31:0] free_cntr  ;
reg [15:0] cntr ; 
reg [3:0] fbr; 
 
always @(posedge clk)  fbr[1:0] <=  { fbr[0] , fb }; 
always @(posedge clk)  if (c_of)  fbr[2] <=   fbr[1] ; 
always @(posedge clk)  fbr[3] <= fbr[2] ;  
always @(posedge clk)  if (c_of) c<=0; else  c <= c + 1 ;
 
reg  change; always @(posedge clk) change  <=  { fbr[2] , fbr[3]  } == 2'B10  ;
wire free_cntr_of = free_cntr >= (FRQ/DIV_PER_SECOND ) ; 
always@(posedge clk)   if ( free_cntr_of )  free_cntr   <= 0 ; else  free_cntr <= free_cntr+1  ;
always@(posedge clk)   if ( free_cntr_of )  cntr<=0; else if (change ) cntr<=cntr + 1 ; 
always@(posedge clk)   if ( free_cntr_of )  cntr_res <= cntr  ;
always@(posedge clk) cntr_update <= free_cntr_of  ;  

ila_1_1_1_16 your_instance_name (
	.clk(clk), // input wire clk
	.probe0(fb), // input wire [0:0]  probe0  
	.probe1(change), // input wire [0:0]  probe1 
	.probe2(free_cntr_of), // input wire [0:0]  probe2 
	.probe3(cntr_res) // input wire [15:0]  probe3
);



endmodule
 
 

module fan_pwm
#(
parameter FRQ = 50*1000*1000 ,
parameter DIV_PER_SECOND = 1
)(
input CLK_50M,
output FAN_PWM,
output LED0,LED1,LED2,LED3,LED4,LED5,LED6,LED7,
input FAN_FB
);
wire [15:0] led  ;
assign  {  LED7, LED6, LED5, LED4, LED3, LED2, LED1, LED0 }  = ( led[15:8] != 0 ) ? 8'hff : led[7:0] ;
    pwm_ctlr #(
        .FRQ(FRQ),   // input clock frequency
        .PWM_FRQ(25_000),   // PWM frequency 25 kHz
        .OUT_INVERT(1)      // invert the output
    ) pwm_instance (
        .clk(CLK_50M),          // clock input
        .value( 80 ),      // duty value
        .pwm(FAN_PWM)          // PWM output
    );

     fan_cntr #(
        .FRQ(FRQ),          // input clock frequency
        .DIV_PER_SECOND( DIV_PER_SECOND )        // update rate of the speed counter
    ) fan_cntr_instance (
        .clk(CLK_50M),                  // clock input
        .cntr_res( led ),       // counter result output
        .cntr_update(  ), // counter update strobe
        .fb(FAN_FB )                    // fan tachometer feedback
    );    
endmodule
