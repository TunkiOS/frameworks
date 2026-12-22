#pragma once
#include <os/availability.h>
#include <Kerberos/krb5.h>
#include <sys/socket.h>

#ifdef __cplusplus
extern "C" {
#endif

enum locate_service_type {
    locate_service_kdc = 1,
    locate_service_master_kdc,
    locate_service_kadmin,
    locate_service_krb524,
    locate_service_kpasswd
};

struct krb5plugin_service_locate_ftable {
    int minor_version;
    krb5_error_code (*init)(krb5_context, void **);
    void (*fini)(void *);
    krb5_error_code (*lookup)(void *, enum locate_service_type, const char *, int, int, int (*)(void *, int, struct sockaddr *), void *);
};
typedef struct krb5plugin_service_locate_ftable krb5plugin_service_locate_ftable;

#ifdef __cplusplus
}
#endif
