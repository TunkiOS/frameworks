/* Options of a TCP socket, at the level of IPPROTO_TCP. See tcp(4). */
#ifndef _SYSROOT_NETINET_TCP_H
#define _SYSROOT_NETINET_TCP_H

#include <sys/types.h>

#define TCP_NODELAY 0x01
#define TCP_MAXSEG 0x02
#define TCP_NOPUSH 0x04
#define TCP_NOOPT 0x08
#define TCP_KEEPALIVE 0x10
#define TCP_CONNECTIONTIMEOUT 0x20
#define PERSIST_TIMEOUT 0x40
#define TCP_RXT_CONNDROPTIME 0x80
#define TCP_RXT_FINDROP 0x100
#define TCP_KEEPINTVL 0x101
#define TCP_KEEPCNT 0x102
#define TCP_SENDMOREACKS 0x103
#define TCP_ENABLE_ECN 0x104
#define TCP_FASTOPEN 0x105
#define TCP_CONNECTION_INFO 0x106
#define TCP_NOTSENT_LOWAT 0x201

/* What TCP_CONNECTION_INFO reads: times are in milliseconds, windows and
 * amounts in bytes. */
struct tcp_connection_info {
    u_int8_t tcpi_state;
    u_int8_t tcpi_snd_wscale;
    u_int8_t tcpi_rcv_wscale;
    u_int8_t __pad1;
    u_int32_t tcpi_options;
    u_int32_t tcpi_flags;
    u_int32_t tcpi_rto;
    u_int32_t tcpi_maxseg;
    u_int32_t tcpi_snd_ssthresh;
    u_int32_t tcpi_snd_cwnd;
    u_int32_t tcpi_snd_wnd;
    u_int32_t tcpi_snd_sbbytes;
    u_int32_t tcpi_rcv_wnd;
    u_int32_t tcpi_rttcur;
    u_int32_t tcpi_srtt;
    u_int32_t tcpi_rttvar;
    /* TCP fast open (RFC 7413). */
    u_int32_t tcpi_tfo_cookie_req : 1;
    u_int32_t tcpi_tfo_cookie_rcv : 1;
    u_int32_t tcpi_tfo_syn_loss : 1;
    u_int32_t tcpi_tfo_syn_data_sent : 1;
    u_int32_t tcpi_tfo_syn_data_acked : 1;
    u_int32_t tcpi_tfo_syn_data_rcv : 1;
    u_int32_t tcpi_tfo_cookie_req_rcv : 1;
    u_int32_t tcpi_tfo_cookie_sent : 1;
    u_int32_t tcpi_tfo_cookie_invalid : 1;
    u_int32_t tcpi_tfo_cookie_wrong : 1;
    u_int32_t tcpi_tfo_no_cookie_rcv : 1;
    u_int32_t tcpi_tfo_heuristics_disable : 1;
    u_int32_t tcpi_tfo_send_blackhole : 1;
    u_int32_t tcpi_tfo_recv_blackhole : 1;
    u_int32_t tcpi_tfo_onebyte_proxy : 1;
    u_int32_t __pad2 : 17;
    u_int64_t tcpi_txpackets __attribute__((aligned(8)));
    u_int64_t tcpi_txbytes __attribute__((aligned(8)));
    u_int64_t tcpi_txretransmitbytes __attribute__((aligned(8)));
    u_int64_t tcpi_rxpackets __attribute__((aligned(8)));
    u_int64_t tcpi_rxbytes __attribute__((aligned(8)));
    u_int64_t tcpi_rxoutoforderbytes __attribute__((aligned(8)));
    u_int64_t tcpi_txretransmitpackets __attribute__((aligned(8)));
};

#endif
