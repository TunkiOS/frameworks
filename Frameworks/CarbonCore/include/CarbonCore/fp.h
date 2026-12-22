#pragma once
#include <os/availability.h>
#include <math.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const double_t pi API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double compound(double rate, double periods) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double annuity(double rate, double periods) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double_t randomx(double_t *x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
typedef short relop;

enum {
    GREATERTHAN = 0,
    LESSTHAN = 1,
    EQUALTO = 2,
    UNORDERED = 3
};
extern relop relation(double_t x, double_t y) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#define SIGDIGLEN 36
#define DECSTROUTLEN 80
#define FLOATDECIMAL ((char)(0))
#define FIXEDDECIMAL ((char)(1))

struct decimal {
    char sgn;
    char unused;
    short exp;
    struct {
        unsigned char length;
        unsigned char text[36];
        unsigned char unused;
    } sig;
};
typedef struct decimal decimal;

struct decform {
    char style;
    char unused;
    short digits;
};
typedef struct decform decform;
extern void num2dec(const decform *f, double_t x, decimal *d) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double_t dec2num(const decimal *d) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void dec2str(const decform *f, const decimal *d, char *s) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void str2dec(const char *s, short *ix, decimal *d, short *vp) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern float dec2f(const decimal *d) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern short dec2s(const decimal *d) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long dec2l(const decimal *d) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern relop relationl(long double x, long double y);
extern void num2decl(const decform *f, long double x, decimal *d);
extern long double dec2numl(const decimal *d);
extern double x80tod(const extended80 *x80) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void dtox80(const double *x, extended80 *x80) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void x80told(const extended80 *x80, long double *x);
extern void ldtox80(const long double *x, extended80 *x80);

#ifdef __cplusplus
}
#endif
