module BEEP
#(
parameter TIME_500MS = 25'd24999999, //count value for 0.5 s
parameter DO = 18'd190839 , //divider count for tone "Do" (262 Hz)
parameter RE = 18'd170067 , //divider count for tone "Re" (294 Hz)
parameter MI = 18'd151514 , //divider count for tone "Mi" (330 Hz)
parameter FA = 18'd143265 , //divider count for tone "Fa" (349 Hz)
parameter SO = 18'd127550 , //divider count for tone "Sol" (392 Hz)
parameter LA = 18'd113635 , //divider count for tone "La" (440 Hz)
parameter XI = 18'd101214 //divider count for tone "Si" (494 Hz)
 )
 (
 input wire sys_clk , //system clock, 50 MHz
 input wire sys_rst , //system reset, active high

 output reg beep //buzzer control output
 );

 reg [24:0] cnt ; 
 reg [17:0] freq_cnt ; 
 reg [2:0] cnt_500ms ;
 reg [17:0] freq_data ; 


 wire [16:0] duty_data ;


 assign duty_data = freq_data >> 1'b1;

 always@(posedge sys_clk )
 if(sys_rst == 1'b1)
 cnt <= 25'd0;
 else if(cnt == TIME_500MS )
 cnt <= 25'd0;
 else
 cnt <= cnt + 1'b1;


 always@(posedge sys_clk )
 if(sys_rst == 1'b1)
 cnt_500ms <= 3'd0;
 else if(cnt == TIME_500MS && cnt_500ms == 6)
 cnt_500ms <= 3'd0;
 else if(cnt == TIME_500MS)
 cnt_500ms <= cnt_500ms + 1'b1;


 always@(posedge sys_clk )
 if(sys_rst == 1'b1)
 freq_data <= DO;
 else case(cnt_500ms)
 0: freq_data <= DO;
 1: freq_data <= RE;
 2: freq_data <= MI;
 3: freq_data <= FA;
 4: freq_data <= SO;
 5: freq_data <= LA;
 6: freq_data <= XI;
 default: freq_data <= DO;
 endcase


 always@(posedge sys_clk )
 if(sys_rst == 1'b1)
 freq_cnt <= 18'd0;
     else if(freq_cnt == freq_data || cnt == TIME_500MS)
 freq_cnt <= 18'd0;
 else
    freq_cnt <= freq_cnt + 1'b1;

 always@(posedge sys_clk )
 if(sys_rst == 1'b1)
 beep <= 1'b0;
 else if(freq_cnt >= duty_data)
 beep <= 1'b1;
 else
 beep <= 1'b0;

 endmodule