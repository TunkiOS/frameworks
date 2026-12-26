/* Message catalogs: catopen(3), catgets(3), catclose(3). */
#ifndef _SYSROOT_NL_TYPES_H
#define _SYSROOT_NL_TYPES_H

#include <_darwin/types.h>

/* The set a catalog's messages are in when it names none, and the flag that
 * has catopen follow LC_MESSAGES. */
#define NL_SETD 1
#define NL_CAT_LOCALE 1

typedef struct __nl_cat_d *nl_catd;
typedef __darwin_nl_item nl_item;

__BEGIN_DECLS
nl_catd catopen(const char *name, int flag);
char *catgets(nl_catd catalog, int set, int message, const char *otherwise);
int catclose(nl_catd catalog);
__END_DECLS

#endif
