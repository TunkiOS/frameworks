#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/types.h>
#include <stdarg.h>

typedef long errcode_t;
typedef void (*com_err_handler_t)(const char *, errcode_t, const char *, va_list);

#ifdef __cplusplus
extern "C" {
#endif

struct error_table {
    const char *const *const messages;
    int32_t base;
    int32_t count;
};
void com_err(const char *progname, errcode_t code, const char *format, ...);
void com_err_va(const char *progname, errcode_t code, const char *format, va_list args);
const char *error_message(errcode_t code);
com_err_handler_t set_com_err_hook(com_err_handler_t handler);
com_err_handler_t reset_com_err_hook(void);
errcode_t add_error_table(const struct error_table *et);
errcode_t remove_error_table(const struct error_table *et);

#ifdef __cplusplus
}
#endif
