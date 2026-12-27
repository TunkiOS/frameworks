/* Sockets. POSIX <sys/socket.h>; see socket(2), getsockopt(2), send(2),
 * recv(2) and sendfile(2). */
#ifndef _SYSROOT_SYS_SOCKET_H
#define _SYSROOT_SYS_SOCKET_H

#include <_darwin/iovec.h>
#include <sys/types.h>

typedef __uint8_t sa_family_t;
typedef __darwin_socklen_t socklen_t;

/* Kinds of socket. */
#define SOCK_STREAM 1
#define SOCK_DGRAM 2
#define SOCK_RAW 3
#define SOCK_RDM 4
#define SOCK_SEQPACKET 5

/* Address families, and the protocol families of the same numbers. */
#define AF_UNSPEC 0
#define AF_UNIX 1
#define AF_LOCAL AF_UNIX
#define AF_INET 2
#define AF_ROUTE 17
#define AF_LINK 18
#define AF_INET6 30
#define AF_SYSTEM 32
#define AF_VSOCK 40
#define PF_UNSPEC AF_UNSPEC
#define PF_UNIX AF_UNIX
#define PF_LOCAL AF_LOCAL
#define PF_INET AF_INET
#define PF_ROUTE AF_ROUTE
#define PF_LINK AF_LINK
#define PF_INET6 AF_INET6
#define PF_SYSTEM AF_SYSTEM
#define PF_VSOCK AF_VSOCK

/* The options of getsockopt(2) at the level of the socket: switches... */
#define SOL_SOCKET 0xffff
#define SO_DEBUG 0x0001
#define SO_ACCEPTCONN 0x0002
#define SO_REUSEADDR 0x0004
#define SO_KEEPALIVE 0x0008
#define SO_DONTROUTE 0x0010
#define SO_BROADCAST 0x0020
#define SO_USELOOPBACK 0x0040
#define SO_LINGER 0x0080
#define SO_OOBINLINE 0x0100
#define SO_REUSEPORT 0x0200
#define SO_TIMESTAMP 0x0400

/* ...and values. */
#define SO_SNDBUF 0x1001
#define SO_RCVBUF 0x1002
#define SO_SNDLOWAT 0x1003
#define SO_RCVLOWAT 0x1004
#define SO_SNDTIMEO 0x1005
#define SO_RCVTIMEO 0x1006
#define SO_ERROR 0x1007
#define SO_TYPE 0x1008
#define SO_NREAD 0x1020
#define SO_NOSIGPIPE 0x1022
#define SO_NWRITE 0x1024
#define SO_LINGER_SEC 0x1080
#define SO_NET_SERVICE_TYPE 0x1116

/* The kinds of traffic SO_NET_SERVICE_TYPE names. */
#define NET_SERVICE_TYPE_BE 0  /* best effort */
#define NET_SERVICE_TYPE_BK 1  /* background */
#define NET_SERVICE_TYPE_SIG 2 /* signaling */
#define NET_SERVICE_TYPE_VI 3  /* interactive video */
#define NET_SERVICE_TYPE_VO 4  /* interactive voice */
#define NET_SERVICE_TYPE_RV 5  /* responsive multimedia */
#define NET_SERVICE_TYPE_AV 6  /* streamed multimedia */
#define NET_SERVICE_TYPE_OAM 7 /* operation and management */
#define NET_SERVICE_TYPE_RD 8  /* responsive data */

/* The argument of SO_LINGER. */
struct linger {
    int l_onoff;
    int l_linger;
};

/* An address: its length, its family, and then what the family says. */
struct sockaddr {
    __uint8_t sa_len;
    sa_family_t sa_family;
    char sa_data[14];
};

/* Room for an address of any family, aligned for all of them. */
struct sockaddr_storage {
    __uint8_t ss_len;
    sa_family_t ss_family;
    char __ss_pad1[6];
    __int64_t __ss_align;
    char __ss_pad2[112];
};

/* Messages in several parts, with control data. */
struct msghdr {
    void *msg_name;
    socklen_t msg_namelen;
    struct iovec *msg_iov;
    int msg_iovlen;
    void *msg_control;
    socklen_t msg_controllen;
    int msg_flags;
};
struct cmsghdr {
    socklen_t cmsg_len;
    int cmsg_level;
    int cmsg_type;
};
#define SCM_RIGHTS 1
#define SCM_TIMESTAMP 2
#define SCM_CREDS 3

/* Control messages follow each other in msg_control. Each is a header and
 * its data, and both start on a multiple of four bytes. */
#define _SYSROOT_CMSG_ROUND(length) (((__darwin_size_t)(length) + 3) & ~(__darwin_size_t)3)
#define CMSG_LEN(length) (_SYSROOT_CMSG_ROUND(sizeof(struct cmsghdr)) + (length))
#define CMSG_SPACE(length) (_SYSROOT_CMSG_ROUND(sizeof(struct cmsghdr)) + _SYSROOT_CMSG_ROUND(length))
#define CMSG_DATA(message) ((unsigned char *)(message) + _SYSROOT_CMSG_ROUND(sizeof(struct cmsghdr)))
#define CMSG_FIRSTHDR(header) \
    ((header)->msg_controllen < sizeof(struct cmsghdr) ? (struct cmsghdr *)0 : (struct cmsghdr *)(header)->msg_control)
#define CMSG_NXTHDR(header, message) _sysroot_next_control((header), (message))

static __inline__ __attribute__((__always_inline__, __unused__))
struct cmsghdr *_sysroot_next_control(const struct msghdr *header, const struct cmsghdr *message)
{
    __darwin_size_t after;
    if (!message)
        return CMSG_FIRSTHDR(header);
    after = (__darwin_size_t)((const char *)message - (const char *)header->msg_control)
        + _SYSROOT_CMSG_ROUND(message->cmsg_len);
    if (after + sizeof(struct cmsghdr) > header->msg_controllen)
        return (struct cmsghdr *)0;
    return (struct cmsghdr *)((char *)header->msg_control + after);
}

/* Flags of send(2) and recv(2). */
#define MSG_OOB 0x1
#define MSG_PEEK 0x2
#define MSG_DONTROUTE 0x4
#define MSG_EOR 0x8
#define MSG_TRUNC 0x10
#define MSG_CTRUNC 0x20
#define MSG_WAITALL 0x40
#define MSG_DONTWAIT 0x80
#define MSG_EOF 0x100
#define MSG_NOSIGNAL 0x80000

/* The longest queue listen(2) keeps, and what shutdown(2) shuts. */
#define SOMAXCONN 128
#define SHUT_RD 0
#define SHUT_WR 1
#define SHUT_RDWR 2

/* What sendfile(2) sends before and after the file. */
struct sf_hdtr {
    struct iovec *headers;
    int hdr_cnt;
    struct iovec *trailers;
    int trl_cnt;
};

__BEGIN_DECLS

int socket(int, int, int);
int socketpair(int, int, int, int *);
int bind(int, const struct sockaddr *, socklen_t);
int listen(int, int);
int accept(int, struct sockaddr *_SYSROOT_RESTRICT, socklen_t *_SYSROOT_RESTRICT);
int connect(int, const struct sockaddr *, socklen_t);
int shutdown(int, int);
int getsockname(int, struct sockaddr *_SYSROOT_RESTRICT, socklen_t *_SYSROOT_RESTRICT);
int getpeername(int, struct sockaddr *_SYSROOT_RESTRICT, socklen_t *_SYSROOT_RESTRICT);
int getsockopt(int, int, int, void *_SYSROOT_RESTRICT, socklen_t *_SYSROOT_RESTRICT);
int setsockopt(int, int, int, const void *, socklen_t);
ssize_t send(int, const void *, size_t, int);
ssize_t sendto(int, const void *, size_t, int, const struct sockaddr *, socklen_t);
ssize_t sendmsg(int, const struct msghdr *, int);
ssize_t recv(int, void *, size_t, int);
ssize_t recvfrom(int, void *, size_t, int, struct sockaddr *_SYSROOT_RESTRICT, socklen_t *_SYSROOT_RESTRICT);
ssize_t recvmsg(int, struct msghdr *, int);
int sockatmark(int);
int sendfile(int, int, off_t, off_t *, struct sf_hdtr *, int);

__END_DECLS

#endif
