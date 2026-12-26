/* Keys from passwords: PBKDF2, RFC 8018. See CCKeyDerivationPBKDF(3cc). */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONKEYDERIVATION_H
#define _SYSROOT_COMMONCRYPTO_COMMONKEYDERIVATION_H

#include <CommonCrypto/CommonCryptoError.h>
#include <CommonCrypto/CommonDigest.h>
#include <CommonCrypto/CommonHMAC.h>
#include <stddef.h>

typedef uint32_t CCPBKDFAlgorithm;
enum {
    kCCPBKDF2 = 2
};

/* The function it repeats: HMAC with a digest. */
typedef uint32_t CCPseudoRandomAlgorithm;
enum {
    kCCPRFHmacAlgSHA1 = 1,
    kCCPRFHmacAlgSHA224 = 2,
    kCCPRFHmacAlgSHA256 = 3,
    kCCPRFHmacAlgSHA384 = 4,
    kCCPRFHmacAlgSHA512 = 5
};

__BEGIN_DECLS

int CCKeyDerivationPBKDF(CCPBKDFAlgorithm, const char *password, size_t password_size, const uint8_t *salt,
                         size_t salt_size, CCPseudoRandomAlgorithm, unsigned rounds, uint8_t *key, size_t key_size);

/* How many rounds take about so many milliseconds here. */
unsigned CCCalibratePBKDF(CCPBKDFAlgorithm, size_t password_size, size_t salt_size, CCPseudoRandomAlgorithm,
                          size_t key_size, uint32_t milliseconds);

__END_DECLS

#endif
