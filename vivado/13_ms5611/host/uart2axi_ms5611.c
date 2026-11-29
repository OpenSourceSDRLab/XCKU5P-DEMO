
 


////////////////////////////////////////////////////////
// RS-232 example
// Compiles with Microsoft Visual C++ 5.0/6.0
// verion 42390034371
// (c) fpga4fun.com KNJN LLC - 2003, 2004, 2005, 2006

#include <windows.h>
#include <stdio.h>
#include <conio.h>
#include <time.h>

////////////////////////////////////////////////////////
HANDLE hCom;

void OpenCom(unsigned int port ,unsigned int baud )
{
	static   char b[10];
	DCB dcb;
	COMMTIMEOUTS ct;
//	printf("%d\n",__LINE__ );
	if (port >= 10 ) sprintf(b,"\\\\.\\COM%d",port);else sprintf(b,"COM%d",port);
//	 printf("%d\n",__LINE__ );
	hCom = CreateFile(b, GENERIC_READ | GENERIC_WRITE, 0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
//	printf("%d\n",__LINE__ );
	if(hCom==INVALID_HANDLE_VALUE) exit(1);
//	printf("%d\n",__LINE__ );
	if(!SetupComm(hCom, 4096, 4096)) exit(1);
//	printf("%d\n",__LINE__ );
	if(!GetCommState(hCom, &dcb)) exit(1);
//	printf("%d\n",__LINE__ );
	dcb.BaudRate = baud ;
	((unsigned int *)(&dcb))[2] = 0x1001;  // set port properties for TXDI + no flow-control
	dcb.ByteSize = 8;
	dcb.Parity = NOPARITY;
	dcb.StopBits = 2;
	printf("%d\n",__LINE__ );
	if(!SetCommState(hCom, &dcb)) {printf("1111");exit(1);}	// set the timeouts to 0
	printf("%d\n",__LINE__ );
	ct.ReadIntervalTimeout = MAXDWORD ;
	ct.ReadTotalTimeoutMultiplier = 0;
	ct.ReadTotalTimeoutConstant = 0;
	ct.WriteTotalTimeoutMultiplier = 0;
	ct.WriteTotalTimeoutConstant = 0;
	if(!SetCommTimeouts(hCom, &ct)) exit(1);
	printf("%d\n",__LINE__ );
	printf("ok to open %s with %d \n",b,baud  );
}

void CloseCom()
{
	CloseHandle(hCom);
}

unsigned int  WriteCom(unsigned char* buf, int len)
{
	unsigned int  nSend;
	if(!WriteFile(hCom, buf, len, &nSend, NULL)) exit(1);
	return nSend;
} 

void WriteComChar(unsigned char b)
{
	WriteCom(&b, 1);
}

unsigned char  ReadCom(unsigned char *buf, int len)
{
	unsigned char  nRec;
	if(!ReadFile(hCom, buf, len, &nRec, NULL)) exit(1);
	return (unsigned char )nRec;
}

unsigned char ReadComChar()
{
	unsigned int  nRec;	char c;  
	do {
			if(!ReadFile(hCom, &c, 1, &nRec, NULL)) {printf(" ReadFile exit ...\n");exit(1);}
		 
	}
	while (nRec==0    ) ; 
	return   c  ;
}

unsigned char ReadComCharTimeOut(int * msec)
{
	int de ;
	int start = clock();
	int end =start + *msec ;*msec=0;
	unsigned int  nRec;	char c;  
	do {
			if(!ReadFile(hCom, &c, 1, &nRec, NULL)) exit(1);
		    if (end <= clock()){ *msec = -1 ; break;}
	}
	while (nRec==0    ) ; 
	return   c  ;
}
 
static unsigned char get_byte(unsigned int u,int idx){
unsigned char r0,r1,r2,r3 ;
r0=u&0xff; u>>=8;
r1=u&0xff; u>>=8;
r2=u&0xff; u>>=8;
r3=u&0xff;

if (idx==0)return r0;else 
if (idx==1)return r1;else 
if (idx==2)return r2;else 
if (idx==3)return r3;
}





unsigned int uart2master_wr(unsigned int addr ,unsigned int dat){
static  unsigned char buff[20] ={0};
unsigned int  sum = 0  ;
unsigned int r ; 
int i ;
for(i=0;i<20;++i)buff[i]=0;
WriteCom(buff,12);
printf(" WriteCom OVER ...\n");
buff[0]=0x55;   
buff[1]=0xaa;
buff[2]=0x05; // write command 

buff[3]=get_byte(addr,3);
buff[4]=get_byte(addr,2);
buff[5]=get_byte(addr,1);
buff[6]=get_byte(addr,0);

buff[7] =get_byte(dat,3); 
buff[8] =get_byte(dat,2);
buff[9] =get_byte(dat,1);
buff[10]=get_byte(dat,0);

for(sum=0,i=3;i<=10;++i) sum += buff[i] ;
buff[11]=sum &0xff;
WriteCom(buff,12);


printf(" WriteCom 2 OVER ...\n");
buff[0] = ReadComChar();//if (i==0) { printf("wr: can not read serial,so exit \n");exit(-1); } 
printf(" ReadComChar OVER ...\n");
r = buff[0] ; 
return r ; 

} ////checked OK
 


unsigned int uart2master_rd(unsigned int addr ){

static  unsigned char buff[20];
unsigned char   sum = 0  ;
unsigned int r ; 
int i ;
buff[0]=0x55;   
buff[1]=0xaa;
buff[2]=0x03; // read command 

buff[3]=get_byte(addr,3);
buff[4]=get_byte(addr,2);
buff[5]=get_byte(addr,1);
buff[6]=get_byte(addr,0);
 

for(sum=0,i=3;i<=6;++i) sum+=buff[i];
buff[7]=sum&0xff ;

WriteCom(buff,8);

buff[0] = ReadComChar();//(&i); if ( i == 0 ) { printf("1 can not read serial,so exit \n");exit(-1); } ;//[31:24]
buff[1] = ReadComChar();//(&i); if ( i == 0 ) { printf("2 can not read serial,so exit \n");exit(-1); } ;//[23:16]
buff[2] = ReadComChar();//(&i); if ( i == 0 ) { printf("3 can not read serial,so exit \n");exit(-1); } ;//[15:8]
buff[3] = ReadComChar();//(&i); if ( i == 0 ) { printf("3 can not read serial,so exit \n");exit(-1); } ;//[7:0]
buff[4] = ReadComChar();// if ( i == 0 ) { printf("4 can not read serial,so exit \n");exit(-1); } ;//ERROR
buff[5] = ReadComChar();// if ( i == 0 ) { printf("5 can not read serial,so exit \n");exit(-1); } ;//CHKSUM

for(sum=0,i=0;i<=4;++i) sum+=buff[i];
 if ( buff[5] != sum )  { printf("uart2master_rd check sum error local sum is %02x %02x  \n",buff[5],sum &0xff); exit(-1);}
if (buff[4])printf("err bit is %d \n",buff[4]);

r  = buff[0] ; r <<= 8 ;
r |= buff[1] ; r <<= 8 ;
r |= buff[2] ; r <<= 8 ;
r |= buff[3] ;  

return r ; 

}





void test_reg_loop (unsigned int addr ,unsigned int c){
unsigned int  r ,t;  
t = 0xabcdef01 ;
while(c--) {
t++;
uart2master_wr(addr,t);
printf(" uart2master_wr OVER ...\n");
r = uart2master_rd(addr);
printf(" uart2master_rd OVER ...\n");
printf("r = %08X\n",r);
if ( t != r){  printf("error  %08X   %08X  \n",t,r);exit(-1);} 
}
printf("test_reg_loop test passed. \n");
}









































#define int64_t  unsigned long long  

#include <string.h>
#include "math.h"
 

#define MS5607_MAN_BASE  0x44a40000

#define MS5607_ADDRESS                (0x77)
#define MS5607_CMD_ADC_READ           (0x00)
#define MS5607_CMD_RESET              (0x1E)
#define MS5607_CMD_CONV_D1            (0x40)
#define MS5607_CMD_CONV_D2            (0x50)
#define MS5607_CMD_READ_PROM          (0xA2)

typedef enum
{
    MS5607_ULTRA_HIGH_RES   = 0x08,
    MS5607_HIGH_RES         = 0x06,
    MS5607_STANDARD         = 0x04,
    MS5607_LOW_POWER        = 0x02,
    MS5607_ULTRA_LOW_POWER  = 0x00
} ms5611_osr_t;

	static unsigned short  fc[6];
    static unsigned char  ct;
	static unsigned char  uosr;
	static int  TEMP2;
	static int64_t OFF2, SENS2;
	static unsigned int D1,D2;


	void wr_reg_ms5607(int i,unsigned int x){
		unsigned int  addr ;
		addr = MS5607_MAN_BASE ;
		addr+=i*4;
		uart2master_wr(addr,x);
		//*addr = x ;
	}

	unsigned int  rd_reg_ms5607(int i){
		unsigned int addr ;
		addr =  MS5607_MAN_BASE ;
		addr += i*4 ;
		return uart2master_rd( addr ) ;
	}

static unsigned int ms5607_get_fifo(){
	unsigned int t ;
	//3'h2   : reg_data_out <= { fifo_empty,fifo_full,14'b0, fifo_cntr[15:0] };
	while(1){t = rd_reg_ms5607(2); t &= 1<<31 ; if (t==0) break;} ;
	t = rd_reg_ms5607(1);
//	printf("ms5607_get_fifo get %06x\r\n",t);
	return t;
}


unsigned int rd_fifo_len (){
	unsigned int i = rd_reg_ms5607(2);
	i &=0x3f;
//	printf("rd-fifo_len = %d \r\n",i);
//	printf("%d\r\n",i);
	return i;
}

int ms5607_init(){
	unsigned int i ;
	wr_reg_ms5607(5,0xaaaa5555);
	i = rd_reg_ms5607(5);
 	printf("readback %0x \r\n",i);
 ///	if (i!=0xaaaa5556) {printf("ms5607_init fail for this reg can not access\r\n");return 1;}
	uosr = MS5607_ULTRA_HIGH_RES ;
	wr_reg_ms5607 (  3 , MS5607_CMD_CONV_D1 + uosr  );
	wr_reg_ms5607 (  4 , MS5607_CMD_CONV_D2 + uosr  );

    sleep(1);
	i = rd_reg_ms5607(2);
	i &=0x3f;
	printf("FIFO SIZE is %d\r\n",i );
	for (i=0;i<6;++i) 	{
		fc[i] = ms5607_get_fifo() ;
		printf("fc[%d]=0x%x\r\n",i,fc[i]);
	}
}

void ms5607_up_D1_D2(){
	D1 = ms5607_get_fifo() & 0xffffff ;
	D2 = ms5607_get_fifo() & 0xffffff ;
}

int   ms5607_readPressure(int  compensation)
{
     int  dT = D2 - (unsigned int )fc[4] * 256;
    int64_t SENS = (int64_t)fc[0] * 32768 *2+ (int64_t)fc[2] * dT / 128;
    int64_t MY_OFF = (int64_t)fc[1] * 65536*2 + (int64_t)fc[3] * dT / 64;
    if (compensation)
    {
	 int  TEMP = 2000 + ((int64_t) dT * fc[5]) / 8388608;
	OFF2 = 0;
	SENS2 = 0;
	if (TEMP < 2000)
	{
	    OFF2 = 5 * ((TEMP - 2000) * (TEMP - 2000)) / 2;
	    SENS2 = 5 * ((TEMP - 2000) * (TEMP - 2000)) / 4;
	}
	if (TEMP < -1500)
	{
	    OFF2 = OFF2 + 7 * ((TEMP + 1500) * (TEMP + 1500));
	    SENS2 = SENS2 + 11 * ((TEMP + 1500) * (TEMP + 1500)) / 2;
	}
	MY_OFF = MY_OFF - OFF2;
	SENS = SENS - SENS2;
    }
    unsigned int  P = (D1 * SENS / 2097152 - MY_OFF) / 32768;
    return P;
}

double  ms5607_readTemperature(int  compensation){
     int  dT = D2 - (unsigned int )fc[4] * 256;
     int  TEMP = 2000 + ((int64_t) dT * fc[5]) / 8388608;
    TEMP2 = 0;
    if (compensation)
    {
	if (TEMP < 2000)
	{
	    TEMP2 = (dT * dT) / pow(2, 31);
	}
    }
    TEMP = TEMP - TEMP2;
    return ((double)TEMP/100);
}

// Calculate altitude from Pressure & Sea level pressure
double   ms5607_getAltitude(double pressure)
{
	double  seaLevelPressure = 101325.0 ;
	//	double getAltitude(double pressure, double seaLevelPressure = 101325);
    return (44330.0f * (1.0f - pow((double)pressure / (double)seaLevelPressure, 0.1902949f)));
}

// Calculate sea level from Pressure given on specific altitude

/*
 *
 * double  ms5607_getSeaLevel(double pressure, double altitude)
{
    return ((double)pressure / pow(1.0f - ((double)altitude / 44330.0f), 5.255f));
}

*/


void test_ms5607_2(void )
{
  // Read raw values
	float absoluteAltitude ;
	  float relativeAltitude ;
	ms5607_init();

  // Read true temperature & Pressure
while(1){
  ms5607_up_D1_D2();
  double realTemperature = ms5607_readTemperature(0);
  long realPressure = ms5607_readPressure(0);

  // Calculate altitude
    absoluteAltitude = ms5607_getAltitude(realPressure);

    relativeAltitude = ms5607_getAltitude(realPressure);

 //   ms5607_readPressure(int  compensation)
//    ms5607_readTemperature(int  compensation)

 printf("--");

 //printf(" rawTemp = ");
 //printf("%d",rawTemp);
 printf(", realTemp = ");
 printf("%f",realTemperature);
 printf(" *C\n");

// printf(" rawPressure = ");
// printf("%d",rawPressure);
 printf(", realPressure = ");
 printf("%d",realPressure);
 printf(" Pa\n\n\n\n");

 printf(" absoluteAltitude = ");
 printf("%f",absoluteAltitude);
 printf(" m, relativeAltitude = ");
 printf("%f",relativeAltitude);
 printf(" m\n");
 sleep(2);

}


}


#define Sea_Level_Pressure 101325.0


int  Temp ;
int P;
float Height = 0;

void Pressure_Caculate()
{
	int64_t MY_OFF = 0,OFF2 = 0,SENS = 0, SENS2 = 0,T2 = 0;
	int64_t dT = 0;
	dT = D2 - (((int64_t)fc[4]) << 8);
	Temp = 2000 + (((int64_t)dT * fc[5])>>23);
	if(Temp < 2000)
	{
		T2 = ( dT*dT )>>31;
		OFF2 = 5 * (Temp - 2000) * (Temp - 2000) >> 1;
		SENS2 = 5 * (Temp - 2000) * (Temp - 2000) >> 2;
	}
	if(Temp < -1500)
	{
		OFF2 = OFF2 + 7 * (Temp + 1500) * (Temp + 1500);
		SENS2 = SENS2 + ( 11 * (Temp +1500) * (Temp +1500) >> 1 );
	}
	MY_OFF = (((int64_t)fc[1]) << 16) + ((fc[3] * dT) >> 7);
	SENS = (((int64_t)fc[0]) << 15) + ((fc[2] * dT) >> 8);
	MY_OFF -= OFF2;
	Temp -= T2;
	SENS -= SENS2;
	P = (((D1 * SENS)>>21) - MY_OFF)>>15;
	Height = 44330 * (1 - pow(P/Sea_Level_Pressure ,1 / 5.225));
}






void test_ms5607_1(void )
{
	  printf("start to test ms5607 \r\n");
	  ms5607_init();
	  while(1){
	  ms5607_up_D1_D2();
	  Pressure_Caculate();
	  printf("Pressure is %d ,temp is %d ,height is %f\r\n",P,Temp,Height);
	 // rd_fifo_len();
	  sleep(1);
	  rd_fifo_len();
	 // sleep(1);
	  }
}


void  main (){
	char c,t  ;
	unsigned int r ,line ;  
	//printf("enter COMM NO. ==>");
//	scanf("%d",&r);
	r = 28;
	OpenCom(r,115200 ) ;
	 t = 0 ;  
	test_reg_loop(0x44a00000 ,200 )  ; 
	
  //  test_ms5607_2();
	test_ms5607_1() ;  
	
}
