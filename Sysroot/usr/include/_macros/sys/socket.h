/* Function-like macros of <sys/socket.h>: walking the control messages of
 * sendmsg(2) and recvmsg(2) (POSIX, RFC 3542). */
#ifndef _SYSROOT_MACROS_SYS_SOCKET_H_
#define _SYSROOT_MACROS_SYS_SOCKET_H_

/* Control messages and their data start on 4-byte boundaries. */
#define __sysroot_cmsg_header __DARWIN_ALIGN32(sizeof(struct cmsghdr))

/* The data after a header. */
#define CMSG_DATA(cmsg) ((unsigned char *)(cmsg) + __sysroot_cmsg_header)

/* The space l bytes of data take with header and padding, and the value
 * for cmsg_len, which leaves the final padding out. */
#define CMSG_SPACE(l) (__sysroot_cmsg_header + __DARWIN_ALIGN32(l))
#define CMSG_LEN(l) (__sysroot_cmsg_header + (l))

/* The first header of a message, or null when there is no room for one. */
#define CMSG_FIRSTHDR(mhdr) \
    ((mhdr)->msg_controllen < sizeof(struct cmsghdr) \
     ? (struct cmsghdr *)0 : (struct cmsghdr *)(mhdr)->msg_control)

/* The header after cmsg, or null when what is left of the control buffer
 * cannot hold one. A null cmsg asks for the first header. */
#define __sysroot_cmsg_after(cmsg) \
    ((unsigned char *)(cmsg) + __DARWIN_ALIGN32(((const struct cmsghdr *)(cmsg))->cmsg_len))
#define CMSG_NXTHDR(mhdr, cmsg) \
    ((unsigned char *)(cmsg) == (unsigned char *)0 ? CMSG_FIRSTHDR(mhdr) : \
     __sysroot_cmsg_after(cmsg) + sizeof(struct cmsghdr) > \
         (unsigned char *)(mhdr)->msg_control + (mhdr)->msg_controllen \
     ? (struct cmsghdr *)0 : (struct cmsghdr *)(void *)__sysroot_cmsg_after(cmsg))

#endif
