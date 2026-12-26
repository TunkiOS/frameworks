/* What a command's exit status says of its failure: sysexits(3). */
#ifndef _SYSROOT_SYSEXITS_H
#define _SYSROOT_SYSEXITS_H

#define EX_OK 0

#define EX_USAGE 64       /* wrong arguments */
#define EX_DATAERR 65     /* wrong input data */
#define EX_NOINPUT 66     /* no readable input file */
#define EX_NOUSER 67      /* unknown user */
#define EX_NOHOST 68      /* unknown host */
#define EX_UNAVAILABLE 69 /* a needed service is missing */
#define EX_SOFTWARE 70    /* a fault of the program's own */
#define EX_OSERR 71       /* the system refused, as in a failed fork */
#define EX_OSFILE 72      /* a system file is missing or wrong */
#define EX_CANTCREAT 73   /* no output file could be made */
#define EX_IOERR 74       /* reading or writing failed */
#define EX_TEMPFAIL 75    /* worth trying again later */
#define EX_PROTOCOL 76    /* the other side broke the protocol */
#define EX_NOPERM 77      /* not permitted */
#define EX_CONFIG 78      /* wrong configuration */

#endif
