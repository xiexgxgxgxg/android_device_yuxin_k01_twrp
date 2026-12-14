// Optional, freestanding AArch64 recovery logger. No libc or Android services required.
typedef long L;
static L call(L n,L a,L b,L c,L d,L e) {
    register L x8 asm("x8")=n, x0 asm("x0")=a, x1 asm("x1")=b,
        x2 asm("x2")=c, x3 asm("x3")=d, x4 asm("x4")=e;
    asm volatile("svc 0":"+r"(x0):"r"(x8),"r"(x1),"r"(x2),"r"(x3),"r"(x4):"memory");
    return x0;
}
#define sys(n,a,b,c,d,e) call(n,(L)(a),(L)(b),(L)(c),(L)(d),(L)(e))
#define at -100
static void closefd(int fd){sys(57,fd,0,0,0,0);}
static void delay(void){L t[]={0,250000000};sys(101,t,0,0,0,0);}
static int check(const char *path,const char *value){
    char b[256]; int fd=sys(56,at,path,0,0,0);
    if(fd<0)return 0;
    int n=sys(63,fd,b,sizeof b,0,0);closefd(fd);
    for(int i=0;i<n;i++){
        int j=0;while(value[j] && i+j<n && b[i+j]==value[j])j++;
        if(!value[j])return 1;
    }
    return 0;
}
static char buf[524288];
static void save(const char *path,L n){
    if(n<=0)return;
    int fd=sys(56,at,path,1|64|512|131072,0600,0);
    if(fd<0)return;
    for(L p=0;p<n;){L r=sys(64,fd,buf+p,n-p,0,0);if(r<=0)break;p+=r;}
    sys(82,fd,0,0,0,0);closefd(fd);
}
static void snapshot(const char *name,const char *path){
    int fd=sys(56,at,path,0,0,0);
    if(fd<0)return;
    L n=sys(63,fd,buf,sizeof buf,0,0);
    closefd(fd);
    save(name,n);
}
static void record(void){
    for(int i=0;i<40 && !check("/sys/class/block/mmcblk0p21/uevent","PARTNAME=cache\n");i++)delay();
    if(!check("/sys/class/block/mmcblk0p21/uevent","PARTNAME=cache\n") ||
       !check("/sys/class/block/mmcblk0p21/dev","179:21\n") ||
       !check("/sys/class/block/mmcblk0p21/start","3506176\n") ||
       !check("/sys/class/block/mmcblk0p21/size","819200\n"))return;
    if(sys(33,at,"/dev/k01cache",060600,(179<<8)|21,0)<0)return;
    if(sys(34,at,"/k01diag",0700,0,0)<0)return;
    if(sys(40,"/dev/k01cache","/k01diag","ext4",1038,0)<0 &&
       sys(40,"/dev/k01cache","/k01diag","ext4",14,0)<0)return;
    sys(34,at,"/k01diag/k01-bootlog",0700,0,0);
    if(sys(49,"/k01diag/k01-bootlog",0,0,0,0)<0)return;
    for(int i=0;i<88;i++){
        if(i==0||i==3||i==10||i==24||i==48||i==84){
            const char *file=i==0?"00.log":i==3?"01.log":i==10?"03.log":i==24?"06.log":i==48?"12.log":"21.log";
            save(file,sys(116,3,buf,sizeof buf,0,0));
            int fd=sys(56,at,"/tmp/recovery.log",0,0,0);
            if(fd>=0){save("twrp.log",sys(63,fd,buf,sizeof buf,0,0));closefd(fd);}
            if(i>=10){
                snapshot("i2c.log","/sys/bus/i2c/devices/1-0038/uevent");
                snapshot("input.log","/proc/bus/input/devices");
                snapshot("usb.log","/sys/class/android_usb/android0/functions");
                snapshot("state.log","/sys/class/android_usb/android0/state");
                snapshot("irq.log","/proc/interrupts");
            }
            int dir=sys(56,at,".",0,0,0);sys(82,dir,0,0,0,0);closefd(dir);
        }
        delay();
    }
    sys(49,"/",0,0,0,0);sys(39,"/k01diag",0,0,0,0);
}
void _start(void){
    static const char *args[]={"/init",0};
    if(sys(38,at,"/init.real",at,"/init",0)==0){
        if(sys(220,17,0,0,0,0)==0){record();sys(93,0,0,0,0,0);}
        sys(221,"/init",args,0,0,0);
    }
    sys(221,"/init.real",args,0,0,0);
    for(;;)delay();
}
