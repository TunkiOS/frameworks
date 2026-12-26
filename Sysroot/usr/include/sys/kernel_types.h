/* The kernel's own structures as programs' headers name them: pointers whose
 * contents are the kernel's. */
#ifndef _SYSROOT_SYS_KERNEL_TYPES_H
#define _SYSROOT_SYS_KERNEL_TYPES_H

#include <stdint.h>
#include <sys/types.h>

/* A block's number on a disk. */
typedef int64_t daddr64_t;

/* Processes, files, and reading and writing. */
typedef struct proc *proc_t;
typedef struct file *file_t;
typedef struct buf *buf_t;
typedef struct uio *uio_t;
typedef struct vfs_context *vfs_context_t;
typedef struct vfstable *vfstable_t;

/* The network: interfaces, their addresses and filters, packets, sockets
 * and routes. */
typedef struct __ifnet *ifnet_t;
typedef struct __ifaddr *ifaddr_t;
typedef struct __ifmultiaddr *ifmultiaddr_t;
typedef struct __ifnet_filter *interface_filter_t;
typedef struct __if_clone *if_clone_t;
typedef struct __mbuf *mbuf_t;
typedef struct __pkthdr *pkthdr_t;
typedef struct __bufattr *bufattr_t;
typedef struct __socket *socket_t;
typedef struct __sockopt *sockopt_t;
typedef struct __rtentry *route_t;

/* Who may do what: an entry of an access list, a list, a file's security,
 * and an action. */
typedef struct kauth_ace *kauth_ace_t;
typedef struct kauth_acl *kauth_acl_t;
typedef struct kauth_filesec *kauth_filesec_t;
typedef int kauth_action_t;

#endif
