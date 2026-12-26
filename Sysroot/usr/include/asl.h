/* The older interface to the system's log. See asl(3). New code uses
 * <os/log.h>. */
#ifndef _SYSROOT_ASL_H
#define _SYSROOT_ASL_H

#include <stdarg.h>
#include <stdint.h>
#include <sys/cdefs.h>

/* A connection to the log, or a message. */
struct __asl_object_s;
typedef struct __asl_object_s *asl_object_t;
typedef asl_object_t aslclient;
typedef asl_object_t aslmsg;

/* How serious a message is. */
#define ASL_LEVEL_EMERG 0
#define ASL_LEVEL_ALERT 1
#define ASL_LEVEL_CRIT 2
#define ASL_LEVEL_ERR 3
#define ASL_LEVEL_WARNING 4
#define ASL_LEVEL_NOTICE 5
#define ASL_LEVEL_INFO 6
#define ASL_LEVEL_DEBUG 7

/* What asl_new() makes: a message, or a query for some. */
#define ASL_TYPE_UNDEF 0xffffffff
#define ASL_TYPE_MSG 0
#define ASL_TYPE_QUERY 1

__BEGIN_DECLS

asl_object_t asl_open(const char *, const char *, uint32_t);
void asl_close(asl_object_t);
asl_object_t asl_new(uint32_t);
void asl_free(asl_object_t);
int asl_set(asl_object_t, const char *, const char *);
const char *asl_get(asl_object_t, const char *);
int asl_log(asl_object_t, asl_object_t, int, const char *, ...) __printflike(4, 5);
int asl_vlog(asl_object_t, asl_object_t, int, const char *, va_list) __printflike(4, 0);
int asl_send(asl_object_t, asl_object_t);

__END_DECLS

#endif
