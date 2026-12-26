/* The floating-point environment: C11 7.6, fenv(3). The values are the bits
 * of the status and control registers. */
#ifndef _SYSROOT_FENV_H
#define _SYSROOT_FENV_H

#include <sys/cdefs.h>

#if defined(__arm64__)

#define FE_INVALID 0x01
#define FE_DIVBYZERO 0x02
#define FE_OVERFLOW 0x04
#define FE_UNDERFLOW 0x08
#define FE_INEXACT 0x10
#define FE_FLUSHTOZERO 0x80 /* a subnormal operand was taken as zero */
#define FE_ALL_EXCEPT (FE_INVALID | FE_DIVBYZERO | FE_OVERFLOW | FE_UNDERFLOW | FE_INEXACT | FE_FLUSHTOZERO)

#define FE_TONEAREST 0x000000
#define FE_UPWARD 0x400000
#define FE_DOWNWARD 0x800000
#define FE_TOWARDZERO 0xc00000

typedef struct {
    unsigned long long __fpsr;
    unsigned long long __fpcr;
} fenv_t;

#elif defined(__x86_64__)

#define FE_INVALID 0x01
#define FE_DENORMALOPERAND 0x02
#define FE_DIVBYZERO 0x04
#define FE_OVERFLOW 0x08
#define FE_UNDERFLOW 0x10
#define FE_INEXACT 0x20
#define FE_ALL_EXCEPT (FE_INVALID | FE_DENORMALOPERAND | FE_DIVBYZERO | FE_OVERFLOW | FE_UNDERFLOW | FE_INEXACT)

#define FE_TONEAREST 0x000
#define FE_DOWNWARD 0x400
#define FE_UPWARD 0x800
#define FE_TOWARDZERO 0xc00

/* The x87's two words, then SSE's one. */
typedef struct {
    unsigned short __control;
    unsigned short __status;
    unsigned int __mxcsr;
    char __reserved[8];
} fenv_t;

#else
#error "fenv.h: no floating-point environment for this architecture"
#endif

typedef unsigned short fexcept_t;

__BEGIN_DECLS

/* The environment a program starts with. */
extern const fenv_t _FE_DFL_ENV;
#define FE_DFL_ENV (&_FE_DFL_ENV)

int feclearexcept(int exceptions);
int feraiseexcept(int exceptions);
int fetestexcept(int exceptions);
int fegetexceptflag(fexcept_t *flags, int exceptions);
int fesetexceptflag(const fexcept_t *flags, int exceptions);

int fegetround(void);
int fesetround(int direction);

int fegetenv(fenv_t *environment);
int feholdexcept(fenv_t *environment);
int fesetenv(const fenv_t *environment);
int feupdateenv(const fenv_t *environment);

__END_DECLS

#endif
