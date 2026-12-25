// The functions of OpenCL that take any number of arguments, which Swift can't define.
#import <OpenCL/opencl.h>
#import <OpenCL/gcl_priv.h>
#include <stdio.h>
#include <stdlib.h>

/// Writes a line where the environment says: Dispatch.swift.
extern void _OpenCLLog(int kind, _Bool hasError, int error, const char *message);

enum { Warning, Error, Fatal };

static void Log(int kind, _Bool hasError, int error, const char *format, va_list arguments) {
    char *message = NULL;
    if (format && vasprintf(&message, format, arguments) >= 0) _OpenCLLog(kind, hasError, error, message);
    free(message);
}

#define LOG(kind, hasError, error) do { \
    va_list arguments; \
    va_start(arguments, fmt); \
    Log(kind, hasError, error, fmt, arguments); \
    va_end(arguments); \
} while (0)

void gcl_log_warning(const char *fmt, ...) { LOG(Warning, 0, 0); }
void gcl_log_error(const char *fmt, ...) { LOG(Error, 0, 0); }
void gcl_log_cl_error(int err, const char *fmt, ...) { LOG(Error, 1, err); }

// These end the program, as the system's do.
void gcl_log_fatal(const char *fmt, ...) { LOG(Fatal, 0, 0); abort(); }
void gcl_log_cl_fatal(int err, const char *fmt, ...) { LOG(Fatal, 1, err); abort(); }

// No kernel can be given, so the arguments aren't read.
cl_int clSetKernelArgsListAPPLE(cl_kernel kernel, cl_uint count, ...) { return CL_INVALID_KERNEL; }
