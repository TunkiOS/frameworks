/* Options on the command line, short and long: getopt(3), getopt_long(3). */
#ifndef _SYSROOT_GETOPT_H
#define _SYSROOT_GETOPT_H

#include <sys/cdefs.h>

/* option.has_arg. */
#define no_argument 0
#define required_argument 1
#define optional_argument 2

struct option {
    const char *name;
    int has_arg;
    int *flag; /* where to store val; null to have it returned */
    int val;
};

__BEGIN_DECLS

extern char *optarg;
extern int optind;
extern int opterr;
extern int optopt;
extern int optreset;

int getopt(int count, char *const arguments[], const char *letters);
int getopt_long(int count, char *const *arguments, const char *letters, const struct option *options, int *index);
int getopt_long_only(int count, char *const *arguments, const char *letters, const struct option *options, int *index);

__END_DECLS

#endif
