/* Internet addresses as text. POSIX <arpa/inet.h>; see inet(3). */
#ifndef _SYSROOT_ARPA_INET_H
#define _SYSROOT_ARPA_INET_H

#include <netinet/in.h>

__BEGIN_DECLS

const char *inet_ntop(int, const void *, char *, socklen_t);
int inet_pton(int, const char *, void *);

/* Version 4 only. */
in_addr_t inet_addr(const char *);
int inet_aton(const char *, struct in_addr *);
char *inet_ntoa(struct in_addr);
in_addr_t inet_network(const char *);
in_addr_t inet_lnaof(struct in_addr);
in_addr_t inet_netof(struct in_addr);
struct in_addr inet_makeaddr(in_addr_t, in_addr_t);

__END_DECLS

#endif
