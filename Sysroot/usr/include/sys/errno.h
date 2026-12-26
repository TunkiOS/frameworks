/* The numbers of errors, from intro(2), and errno itself. */
#ifndef _SYSROOT_SYS_ERRNO_H
#define _SYSROOT_SYS_ERRNO_H

#include <sys/cdefs.h>

typedef int errno_t;

/* Each thread has its own errno; this gives its address. */
__BEGIN_DECLS
int *__error(void);
__END_DECLS
#define errno (*__error())

#define EPERM 1             /* the caller may not do this */
#define ENOENT 2            /* nothing by that name */
#define ESRCH 3             /* no such process */
#define EINTR 4             /* a signal came first */
#define EIO 5               /* the device failed */
#define ENXIO 6             /* no device there */
#define E2BIG 7             /* arguments too long for exec */
#define ENOEXEC 8           /* not in a format that can run */
#define EBADF 9             /* not an open descriptor */
#define ECHILD 10           /* no children to wait for */
#define EDEADLK 11          /* waiting would never end */
#define ENOMEM 12           /* out of memory */
#define EACCES 13           /* permissions forbid it */
#define EFAULT 14           /* a pointer is not valid */
#define ENOTBLK 15          /* not a block device */
#define EBUSY 16            /* in use */
#define EEXIST 17           /* already there */
#define EXDEV 18            /* on another file system */
#define ENODEV 19           /* the device cannot do it */
#define ENOTDIR 20          /* not a directory */
#define EISDIR 21           /* a directory */
#define EINVAL 22           /* a bad argument */
#define ENFILE 23           /* the system has too many files open */
#define EMFILE 24           /* the process has too many files open */
#define ENOTTY 25           /* not a device that takes this ioctl */
#define ETXTBSY 26          /* the program is running */
#define EFBIG 27            /* the file would be too large */
#define ENOSPC 28           /* the disk is full */
#define ESPIPE 29           /* cannot seek here */
#define EROFS 30            /* a read-only file system */
#define EMLINK 31           /* too many links */
#define EPIPE 32            /* nobody is reading */

/* Mathematics. */
#define EDOM 33             /* outside a function's domain */
#define ERANGE 34           /* the result does not fit */

/* Operations that would wait. */
#define EAGAIN 35           /* not now; try again */
#define EWOULDBLOCK EAGAIN
#define EINPROGRESS 36      /* started, and still going */
#define EALREADY 37         /* started before */

/* Sockets and networks. */
#define ENOTSOCK 38         /* not a socket */
#define EDESTADDRREQ 39     /* nowhere to send to */
#define EMSGSIZE 40         /* the message is too long */
#define EPROTOTYPE 41       /* the protocol is for other sockets */
#define ENOPROTOOPT 42      /* no such option */
#define EPROTONOSUPPORT 43  /* no such protocol here */
#define ESOCKTNOSUPPORT 44  /* no such socket type here */
#define ENOTSUP 45          /* not supported */
#define EPFNOSUPPORT 46     /* no such protocol family here */
#define EAFNOSUPPORT 47     /* the family has no such addresses */
#define EADDRINUSE 48       /* the address is taken */
#define EADDRNOTAVAIL 49    /* the address is not this machine's */
#define ENETDOWN 50         /* the network is down */
#define ENETUNREACH 51      /* no way to the network */
#define ENETRESET 52        /* the network dropped the connection */
#define ECONNABORTED 53     /* the connection was given up here */
#define ECONNRESET 54       /* the other end closed it */
#define ENOBUFS 55          /* no room for buffers */
#define EISCONN 56          /* connected already */
#define ENOTCONN 57         /* not connected */
#define ESHUTDOWN 58        /* sending was shut down */
#define ETOOMANYREFS 59     /* too many references */
#define ETIMEDOUT 60        /* no answer in time */
#define ECONNREFUSED 61     /* nobody listens there */
#define EHOSTDOWN 64        /* the host is down */
#define EHOSTUNREACH 65     /* no way to the host */

/* Path names, quotas and network file systems. */
#define ELOOP 62            /* symbolic links without end */
#define ENAMETOOLONG 63     /* the name is too long */
#define ENOTEMPTY 66        /* the directory has entries */
#define EPROCLIM 67         /* too many processes */
#define EUSERS 68           /* too many users */
#define EDQUOT 69           /* over the disk quota */
#define ESTALE 70           /* the server no longer has the file */
#define EREMOTE 71          /* a remote path has a remote part */
#define EBADRPC 72          /* a malformed remote call */
#define ERPCMISMATCH 73     /* another version of remote calls */
#define EPROGUNAVAIL 74     /* the server lacks the program */
#define EPROGMISMATCH 75    /* it has another version of it */
#define EPROCUNAVAIL 76     /* the program lacks the procedure */
#define ENOLCK 77           /* no locks left */
#define ENOSYS 78           /* no such system call */
#define EFTYPE 79           /* the wrong kind of file */
#define EAUTH 80            /* authentication failed */
#define ENEEDAUTH 81        /* authentication is needed */

/* Devices and programs. */
#define EPWROFF 82          /* the device is off */
#define EDEVERR 83          /* the device reports an error */
#define EOVERFLOW 84        /* the value does not fit the type */
#define EBADEXEC 85         /* a bad executable */
#define EBADARCH 86         /* an executable for another processor */
#define ESHLIBVERS 87       /* a library of another version */
#define EBADMACHO 88        /* a malformed Mach-O file */
#define ECANCELED 89        /* cancelled */

/* Messages, text, attributes and streams. */
#define EIDRM 90            /* the identifier was removed */
#define ENOMSG 91           /* no message of that type */
#define EILSEQ 92           /* not a character in this encoding */
#define ENOATTR 93          /* no such attribute */
#define EBADMSG 94          /* a malformed message */
#define EMULTIHOP 95        /* reserved */
#define ENODATA 96          /* no message yet */
#define ENOLINK 97          /* reserved */
#define ENOSR 98            /* no stream resources */
#define ENOSTR 99           /* not a stream */
#define EPROTO 100          /* the protocol failed */
#define ETIME 101           /* a stream's ioctl took too long */
#define EOPNOTSUPP 102      /* the socket cannot do it */

/* Policies, robust mutexes, queues and capabilities. */
#define ENOPOLICY 103       /* no such policy */
#define ENOTRECOVERABLE 104 /* the state is lost */
#define EOWNERDEAD 105      /* the owner ended while holding it */
#define EQFULL 106          /* the queue is full */
#define ENOTCAPABLE 107     /* the descriptor lacks the right */

/* The largest number in use. */
#define ELAST 107

#endif
