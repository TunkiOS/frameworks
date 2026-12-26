/* Random bytes, fit for keys. */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONRANDOM_H
#define _SYSROOT_COMMONCRYPTO_COMMONRANDOM_H

#include <CommonCrypto/CommonCryptoError.h>
#include <stddef.h>

typedef CCCryptorStatus CCRNGStatus;

__BEGIN_DECLS

CCRNGStatus CCRandomGenerateBytes(void *bytes, size_t count);

__END_DECLS

#endif
