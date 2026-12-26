/* Options of a TCP socket, at the level of IPPROTO_TCP. See tcp(4). */
#ifndef _SYSROOT_NETINET_TCP_H
#define _SYSROOT_NETINET_TCP_H

#define TCP_NODELAY 0x01
#define TCP_MAXSEG 0x02
#define TCP_NOPUSH 0x04
#define TCP_NOOPT 0x08
#define TCP_KEEPALIVE 0x10
#define TCP_CONNECTIONTIMEOUT 0x20
#define TCP_KEEPINTVL 0x101
#define TCP_KEEPCNT 0x102
#define TCP_FASTOPEN 0x105

#endif
