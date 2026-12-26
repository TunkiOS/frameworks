/* Messages for the system's log. POSIX <syslog.h>; see syslog(3). */
#ifndef _SYSROOT_SYS_SYSLOG_H
#define _SYSROOT_SYS_SYSLOG_H

#include <_darwin/types.h>
#include <sys/cdefs.h>

/* How serious: the low three bits of a priority. */
#define LOG_EMERG 0
#define LOG_ALERT 1
#define LOG_CRIT 2
#define LOG_ERR 3
#define LOG_WARNING 4
#define LOG_NOTICE 5
#define LOG_INFO 6
#define LOG_DEBUG 7
#define LOG_PRIMASK 7
#define LOG_PRI(priority) ((priority) & LOG_PRIMASK)

/* From what kind of program: the rest of it. */
#define LOG_KERN (0 << 3)
#define LOG_USER (1 << 3)
#define LOG_MAIL (2 << 3)
#define LOG_DAEMON (3 << 3)
#define LOG_AUTH (4 << 3)
#define LOG_SYSLOG (5 << 3)
#define LOG_LPR (6 << 3)
#define LOG_NEWS (7 << 3)
#define LOG_UUCP (8 << 3)
#define LOG_CRON (9 << 3)
#define LOG_AUTHPRIV (10 << 3)
#define LOG_FTP (11 << 3)
#define LOG_LOCAL0 (16 << 3)
#define LOG_LOCAL1 (17 << 3)
#define LOG_LOCAL2 (18 << 3)
#define LOG_LOCAL3 (19 << 3)
#define LOG_LOCAL4 (20 << 3)
#define LOG_LOCAL5 (21 << 3)
#define LOG_LOCAL6 (22 << 3)
#define LOG_LOCAL7 (23 << 3)
#define LOG_FACMASK 0x3f8

/* One level, for setlogmask(). */
#define LOG_MASK(level) (1 << (level))

/* For openlog(). */
#define LOG_PID 0x01
#define LOG_CONS 0x02
#define LOG_ODELAY 0x04
#define LOG_NDELAY 0x08
#define LOG_NOWAIT 0x10
#define LOG_PERROR 0x20

__BEGIN_DECLS

void openlog(const char *, int, int);
void syslog(int, const char *, ...) _SYSROOT_EXTSN(syslog) __attribute__((__not_tail_called__)) __printflike(2, 3);
void vsyslog(int, const char *, __darwin_va_list) __attribute__((__not_tail_called__)) __printflike(2, 0);
void closelog(void);
int setlogmask(int);

__END_DECLS

#endif
