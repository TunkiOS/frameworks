/* Keys encrypted by another key: RFC 3394. See CCSymmetricKeyWrap(3cc). */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONSYMMETRICKEYWRAP_H
#define _SYSROOT_COMMONCRYPTO_COMMONSYMMETRICKEYWRAP_H

#include <CommonCrypto/CommonCryptoError.h>
#include <stddef.h>

typedef uint32_t CCWrappingAlgorithm;
enum {
    kCCWRAPAES = 1
};

__BEGIN_DECLS

/* The first value the RFC names, to start with. */
extern const uint8_t *const CCrfc3394_iv;
extern const size_t CCrfc3394_ivLen;

int CCSymmetricKeyWrap(CCWrappingAlgorithm, const uint8_t *vector, const size_t vector_size,
                       const uint8_t *wrapping_key, size_t wrapping_key_size, const uint8_t *key, size_t key_size,
                       uint8_t *wrapped, size_t *wrapped_size);
int CCSymmetricKeyUnwrap(CCWrappingAlgorithm, const uint8_t *vector, const size_t vector_size,
                         const uint8_t *wrapping_key, size_t wrapping_key_size, const uint8_t *wrapped,
                         size_t wrapped_size, uint8_t *key, size_t *key_size);

/* The size of one from the other's. */
size_t CCSymmetricWrappedSize(CCWrappingAlgorithm, size_t key_size);
size_t CCSymmetricUnwrappedSize(CCWrappingAlgorithm, size_t wrapped_size);

__END_DECLS

#endif
