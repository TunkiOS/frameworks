/* Codes that show a message is from who has the key: HMAC, RFC 2104. See
 * CCHmac(3cc). */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONHMAC_H
#define _SYSROOT_COMMONCRYPTO_COMMONHMAC_H

#include <CommonCrypto/CommonDigest.h>
#include <stddef.h>

/* By which digest; the code is as long as its result. */
typedef uint32_t CCHmacAlgorithm;
enum {
    kCCHmacAlgSHA1 = 0,
    kCCHmacAlgMD5 = 1,
    kCCHmacAlgSHA256 = 2,
    kCCHmacAlgSHA384 = 3,
    kCCHmacAlgSHA512 = 4,
    kCCHmacAlgSHA224 = 5
};

/* A code in progress. */
#define CC_HMAC_CONTEXT_SIZE 96
typedef struct {
    uint32_t ctx[CC_HMAC_CONTEXT_SIZE];
} CCHmacContext;

__BEGIN_DECLS

void CCHmac(CCHmacAlgorithm, const void *key, size_t key_size, const void *data, size_t size, void *code);
void CCHmacInit(CCHmacContext *, CCHmacAlgorithm, const void *key, size_t key_size);
void CCHmacUpdate(CCHmacContext *, const void *data, size_t size);
void CCHmacFinal(CCHmacContext *, void *code);

__END_DECLS

#endif
