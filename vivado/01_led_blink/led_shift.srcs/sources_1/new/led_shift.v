module led_shift#(parameter CNT_MAX = 49_999_999)(
 input       clk  ,
 output reg   [7:0]  led
 );
    
reg [31:0] cntr ; wire cntr_end = cntr == CNT_MAX ; 
always@(posedge clk )   cntr <= ( cntr_end ) ?0:(cntr+1) ;
        
reg [2:0]sec_cntr ;always@(posedge clk ) if (cntr_end)sec_cntr<= sec_cntr+1; 

always@(posedge clk ) led <= 1 <<sec_cntr;

endmodule
