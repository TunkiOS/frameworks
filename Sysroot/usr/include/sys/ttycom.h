/* Requests of ioctl(2) for terminals. See tty(4). */
#ifndef _SYSROOT_SYS_TTYCOM_H
#define _SYSROOT_SYS_TTYCOM_H

#include <_darwin/timeval.h>
#include <sys/ioccom.h>

/* The size of a terminal, in characters and in pixels. */
struct winsize {
    unsigned short ws_row;
    unsigned short ws_col;
    unsigned short ws_xpixel;
    unsigned short ws_ypixel;
};
#define TIOCGWINSZ _IOR('t', 104, struct winsize)
#define TIOCSWINSZ _IOW('t', 103, struct winsize)

/* Settings: struct termios, from <termios.h>. Set them now, when output has
 * drained, or then with unread input thrown away. */
#define TIOCGETA _IOR('t', 19, struct termios)
#define TIOCSETA _IOW('t', 20, struct termios)
#define TIOCSETAW _IOW('t', 21, struct termios)
#define TIOCSETAF _IOW('t', 22, struct termios)

/* The line discipline: read or set it. */
#define TIOCGETD _IOR('t', 26, int)
#define TIOCSETD _IOW('t', 27, int)
#define TTYDISC 0
#define TABLDISC 3
#define SLIPDISC 4
#define PPPDISC 5

/* Modem lines: all of them, some on, some off. */
#define TIOCMGET _IOR('t', 106, int)
#define TIOCMSET _IOW('t', 109, int)
#define TIOCMBIS _IOW('t', 108, int)
#define TIOCMBIC _IOW('t', 107, int)
#define TIOCMODG _IOR('t', 3, int)
#define TIOCMODS _IOW('t', 4, int)
#define TIOCM_LE 0x001
#define TIOCM_DTR 0x002
#define TIOCM_RTS 0x004
#define TIOCM_ST 0x008
#define TIOCM_SR 0x010
#define TIOCM_CTS 0x020
#define TIOCM_CAR 0x040
#define TIOCM_CD TIOCM_CAR
#define TIOCM_RNG 0x080
#define TIOCM_RI TIOCM_RNG
#define TIOCM_DSR 0x100
#define TIOCSDTR _IO('t', 121)
#define TIOCCDTR _IO('t', 120)
#define TIOCMSDTRWAIT _IOW('t', 91, int)
#define TIOCMGDTRWAIT _IOR('t', 90, int)

/* Input and output. */
#define TIOCOUTQ _IOR('t', 115, int)
#define TIOCFLUSH _IOW('t', 16, int)
#define TIOCDRAIN _IO('t', 94)
#define TIOCSDRAINWAIT _IOW('t', 87, int)
#define TIOCGDRAINWAIT _IOR('t', 86, int)
#define TIOCSTI _IOW('t', 114, char)
#define TIOCSTOP _IO('t', 111)
#define TIOCSTART _IO('t', 110)
#define TIOCIXON _IO('t', 129)
#define TIOCIXOFF _IO('t', 128)
#define TIOCSBRK _IO('t', 123)
#define TIOCCBRK _IO('t', 122)
#define TIOCTIMESTAMP _IOR('t', 89, struct timeval)
#define TIOCDCDTIMESTAMP _IOR('t', 88, struct timeval)
#define TIOCDSIMICROCODE _IO('t', 85)

/* Whose terminal it is. */
#define TIOCEXCL _IO('t', 13)
#define TIOCNXCL _IO('t', 14)
#define TIOCGPGRP _IOR('t', 119, int)
#define TIOCSPGRP _IOW('t', 118, int)
#define TIOCSCTTY _IO('t', 97)
#define TIOCNOTTY _IO('t', 113)
#define TIOCSTAT _IO('t', 101)
#define TIOCCONS _IOW('t', 98, int)
#define TIOCSCONS _IO('t', 99)

/* Pseudo-terminals. */
#define TIOCPTYGRANT _IO('t', 84)
#define TIOCPTYGNAME _IOC(IOC_OUT, 't', 83, 128)
#define TIOCPTYUNLK _IO('t', 82)
#define TIOCSIG _IO('t', 95)
#define TIOCEXT _IOW('t', 96, int)
#define TIOCUCNTL _IOW('t', 102, int)

/* Packet mode, and what the first byte of each read then says. */
#define TIOCPKT _IOW('t', 112, int)
#define TIOCPKT_DATA 0x00
#define TIOCPKT_FLUSHREAD 0x01
#define TIOCPKT_FLUSHWRITE 0x02
#define TIOCPKT_STOP 0x04
#define TIOCPKT_START 0x08
#define TIOCPKT_NOSTOP 0x10
#define TIOCPKT_DOSTOP 0x20
#define TIOCPKT_IOCTL 0x40

#endif
