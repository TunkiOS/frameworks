/* The settings of a terminal, and the functions on them. POSIX
 * <termios.h>; see termios(4), tcsetattr(3) and tcsendbreak(3). */
#ifndef _SYSROOT_SYS_TERMIOS_H
#define _SYSROOT_SYS_TERMIOS_H

#include <sys/cdefs.h>
#include <sys/ttycom.h>

typedef unsigned long tcflag_t;
typedef unsigned char cc_t;
typedef unsigned long speed_t;

/* c_cc: the characters that do something, by position. */
#define VEOF 0
#define VEOL 1
#define VEOL2 2
#define VERASE 3
#define VWERASE 4
#define VKILL 5
#define VREPRINT 6
#define VINTR 8
#define VQUIT 9
#define VSUSP 10
#define VDSUSP 11
#define VSTART 12
#define VSTOP 13
#define VLNEXT 14
#define VDISCARD 15
#define VMIN 16
#define VTIME 17
#define VSTATUS 18
#define NCCS 20
#define _POSIX_VDISABLE ((unsigned char)0xff)

struct termios {
    tcflag_t c_iflag;
    tcflag_t c_oflag;
    tcflag_t c_cflag;
    tcflag_t c_lflag;
    cc_t c_cc[NCCS];
    speed_t c_ispeed;
    speed_t c_ospeed;
};

/* c_iflag: what happens to input. */
#define IGNBRK 0x0001
#define BRKINT 0x0002
#define IGNPAR 0x0004
#define PARMRK 0x0008
#define INPCK 0x0010
#define ISTRIP 0x0020
#define INLCR 0x0040
#define IGNCR 0x0080
#define ICRNL 0x0100
#define IXON 0x0200
#define IXOFF 0x0400
#define IXANY 0x0800
#define IMAXBEL 0x2000
#define IUTF8 0x4000

/* c_oflag: what happens to output, and how long to wait after a character. */
#define OPOST 0x0001
#define ONLCR 0x0002
#define OXTABS 0x0004
#define ONOEOT 0x0008
#define OCRNL 0x0010
#define ONOCR 0x0020
#define ONLRET 0x0040
#define OFILL 0x0080
#define OFDEL 0x20000
#define NLDLY 0x0300
#define NL0 0x0000
#define NL1 0x0100
#define NL2 0x0200
#define NL3 0x0300
#define TABDLY 0x0c04
#define TAB0 0x0000
#define TAB1 0x0400
#define TAB2 0x0800
#define TAB3 0x0004
#define CRDLY 0x3000
#define CR0 0x0000
#define CR1 0x1000
#define CR2 0x2000
#define CR3 0x3000
#define FFDLY 0x4000
#define FF0 0x0000
#define FF1 0x4000
#define BSDLY 0x8000
#define BS0 0x0000
#define BS1 0x8000
#define VTDLY 0x10000
#define VT0 0x00000
#define VT1 0x10000

/* c_cflag: the line. */
#define CIGNORE 0x00001
#define CSIZE 0x00300
#define CS5 0x00000
#define CS6 0x00100
#define CS7 0x00200
#define CS8 0x00300
#define CSTOPB 0x00400
#define CREAD 0x00800
#define PARENB 0x01000
#define PARODD 0x02000
#define HUPCL 0x04000
#define CLOCAL 0x08000
#define CCTS_OFLOW 0x10000
#define CRTS_IFLOW 0x20000
#define CRTSCTS (CCTS_OFLOW | CRTS_IFLOW)
#define CDTR_IFLOW 0x40000
#define CDSR_OFLOW 0x80000
#define CCAR_OFLOW 0x100000
#define MDMBUF CCAR_OFLOW

/* c_lflag: editing, echo and signals. */
#define ECHOKE 0x00000001
#define ECHOE 0x00000002
#define ECHOK 0x00000004
#define ECHO 0x00000008
#define ECHONL 0x00000010
#define ECHOPRT 0x00000020
#define ECHOCTL 0x00000040
#define ISIG 0x00000080
#define ICANON 0x00000100
#define ALTWERASE 0x00000200
#define IEXTEN 0x00000400
#define EXTPROC 0x00000800
#define TOSTOP 0x00400000
#define FLUSHO 0x00800000
#define NOKERNINFO 0x02000000
#define PENDIN 0x20000000
#define NOFLSH 0x80000000

/* Speeds are their own numbers. */
#define B0 0
#define B50 50
#define B75 75
#define B110 110
#define B134 134
#define B150 150
#define B200 200
#define B300 300
#define B600 600
#define B1200 1200
#define B1800 1800
#define B2400 2400
#define B4800 4800
#define B7200 7200
#define B9600 9600
#define B14400 14400
#define B19200 19200
#define B28800 28800
#define B38400 38400
#define B57600 57600
#define B76800 76800
#define B115200 115200
#define B230400 230400
#define EXTA B19200
#define EXTB B38400

/* When tcsetattr() acts. */
#define TCSANOW 0
#define TCSADRAIN 1
#define TCSAFLUSH 2
#define TCSASOFT 0x10

/* What tcflush() throws away and what tcflow() does. */
#define TCIFLUSH 1
#define TCOFLUSH 2
#define TCIOFLUSH 3
#define TCOOFF 1
#define TCOON 2
#define TCIOFF 3
#define TCION 4

__BEGIN_DECLS

int tcgetattr(int, struct termios *);
int tcsetattr(int, int, const struct termios *);
int tcdrain(int);
int tcflow(int, int);
int tcflush(int, int);
int tcsendbreak(int, int);
speed_t cfgetispeed(const struct termios *);
speed_t cfgetospeed(const struct termios *);
int cfsetispeed(struct termios *, speed_t);
int cfsetospeed(struct termios *, speed_t);
int cfsetspeed(struct termios *, speed_t);
void cfmakeraw(struct termios *);

__END_DECLS

#endif
