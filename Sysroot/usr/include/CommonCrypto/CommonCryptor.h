/* Encryption with a secret key. See CCCryptor(3cc). */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONCRYPTOR_H
#define _SYSROOT_COMMONCRYPTO_COMMONCRYPTOR_H

#include <CommonCrypto/CommonCryptoError.h>
#include <stdbool.h>
#include <stddef.h>

/* An operation in progress. */
typedef struct _CCCryptor *CCCryptorRef;

/* What to do, and with which cipher. */
typedef uint32_t CCOperation;
enum {
    kCCEncrypt = 0,
    kCCDecrypt = 1
};
typedef uint32_t CCAlgorithm;
enum {
    kCCAlgorithmAES = 0,
    kCCAlgorithmAES128 = kCCAlgorithmAES,
    kCCAlgorithmDES = 1,
    kCCAlgorithm3DES = 2,
    kCCAlgorithmCAST = 3,
    kCCAlgorithmRC4 = 4,
    kCCAlgorithmRC2 = 5,
    kCCAlgorithmBlowfish = 6
};

/* How: CBC unless told that each block stands alone, and with the last block
 * filled up or not. */
typedef uint32_t CCOptions;
enum {
    kCCOptionPKCS7Padding = 0x1,
    kCCOptionECBMode = 0x2
};

/* The same with more to choose from. */
typedef uint32_t CCMode;
enum {
    kCCModeECB = 1,
    kCCModeCBC = 2,
    kCCModeCFB = 3,
    kCCModeCTR = 4,
    kCCModeOFB = 7,
    kCCModeRC4 = 9,
    kCCModeCFB8 = 10
};
typedef uint32_t CCPadding;
enum {
    ccNoPadding = 0,
    ccPKCS7Padding = 1
};
typedef uint32_t CCModeOptions;
enum {
    kCCModeOptionCTR_BE = 0x2
};

/* Bytes in a key, for some ciphers the fewest and the most. */
enum {
    kCCKeySizeAES128 = 16,
    kCCKeySizeAES192 = 24,
    kCCKeySizeAES256 = 32,
    kCCKeySizeDES = 8,
    kCCKeySize3DES = 24,
    kCCKeySizeMinCAST = 5,
    kCCKeySizeMaxCAST = 16,
    kCCKeySizeMinRC4 = 1,
    kCCKeySizeMaxRC4 = 512,
    kCCKeySizeMinRC2 = 1,
    kCCKeySizeMaxRC2 = 128,
    kCCKeySizeMinBlowfish = 8,
    kCCKeySizeMaxBlowfish = 56
};

/* Bytes in a block. */
enum {
    kCCBlockSizeAES128 = 16,
    kCCBlockSizeDES = 8,
    kCCBlockSize3DES = 8,
    kCCBlockSizeCAST = 8,
    kCCBlockSizeRC2 = 8,
    kCCBlockSizeBlowfish = 8
};

/* Bytes an operation needs, for CCCryptorCreateFromData(). */
enum {
    kCCContextSizeAES128 = 404,
    kCCContextSizeDES = 240,
    kCCContextSize3DES = 496,
    kCCContextSizeCAST = 240,
    kCCContextSizeRC4 = 1072
};

__BEGIN_DECLS

/* All at once. The last argument gets the bytes written, or, if there is
 * too little room, those needed. */
CCCryptorStatus CCCrypt(CCOperation, CCAlgorithm, CCOptions, const void *key, size_t key_size, const void *vector,
                        const void *input, size_t input_size, void *output, size_t room, size_t *written);

/* A piece at a time: start, any number of updates, and the end. */
CCCryptorStatus CCCryptorCreate(CCOperation, CCAlgorithm, CCOptions, const void *key, size_t key_size,
                                const void *vector, CCCryptorRef *);
CCCryptorStatus CCCryptorCreateFromData(CCOperation, CCAlgorithm, CCOptions, const void *key, size_t key_size,
                                        const void *vector, const void *memory, size_t size, CCCryptorRef *,
                                        size_t *used);
CCCryptorStatus CCCryptorCreateWithMode(CCOperation, CCMode, CCAlgorithm, CCPadding, const void *vector, const void *key,
                                        size_t key_size, const void *tweak, size_t tweak_size, int rounds, CCModeOptions,
                                        CCCryptorRef *);
CCCryptorStatus CCCryptorUpdate(CCCryptorRef, const void *input, size_t input_size, void *output, size_t room,
                                size_t *written);
CCCryptorStatus CCCryptorFinal(CCCryptorRef, void *output, size_t room, size_t *written);
CCCryptorStatus CCCryptorRelease(CCCryptorRef);

/* How many bytes the next call may write; and the same key again. */
size_t CCCryptorGetOutputLength(CCCryptorRef, size_t input_size, bool final);
CCCryptorStatus CCCryptorReset(CCCryptorRef, const void *vector);

__END_DECLS

#endif
