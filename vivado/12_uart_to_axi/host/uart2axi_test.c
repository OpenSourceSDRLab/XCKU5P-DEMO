
#include <windows.h>
#include <stdio.h>
#include <conio.h>
#include <time.h>

HANDLE hCom;

void OpenCom(unsigned int port ,unsigned int baud )
{
	static   char b[10];
	DCB dcb;
	COMMTIMEOUTS ct;
	if (port >= 10 ) sprintf(b,"\\\\.\\COM%d",port);else sprintf(b,"COM%d",port);
	hCom = CreateFile(b, GENERIC_READ | GENERIC_WRITE, 0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
	if(hCom==INVALID_HANDLE_VALUE) exit(1);
	if(!SetupComm(hCom, 4096, 4096)) exit(1);
	if(!GetCommState(hCom, &dcb)) exit(1);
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

void  main (){
	char c,t  ;
	unsigned int r ,line ;  
		//printf("enter COMM NO. ==>");
	//	scanf("%d",&r);
	r = 27;
	OpenCom(r,115200 ) ;
	 t = 0 ;  
	test_reg_loop(0x44a00000 ,200 )  ; 
	
}
