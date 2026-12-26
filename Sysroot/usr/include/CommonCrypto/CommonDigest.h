/*
 * Digests. See CC_SHA(3cc) and its neighbours. For each there is a function
 * that takes all the data, and three that take it in pieces; the result is
 * written to the caller's bytes. MD2, MD4, MD5 and SHA-1 can be forged, and
 * are for what is not a matter of security.
 */
#ifndef _SYSROOT_COMMONCRYPTO_COMMONDIGEST_H
#define _SYSROOT_COMMONCRYPTO_COMMONDIGEST_H

#include <stdint.h>
#include <sys/cdefs.h>

typedef uint32_t CC_LONG;
typedef uint64_t CC_LONG64;

/* Bytes in a result, and in a block of the data. */
#define CC_MD2_DIGEST_LENGTH 16
#define CC_MD4_DIGEST_LENGTH 16
#define CC_MD5_DIGEST_LENGTH 16
#define CC_SHA1_DIGEST_LENGTH 20
#define CC_SHA224_DIGEST_LENGTH 28
#define CC_SHA256_DIGEST_LENGTH 32
#define CC_SHA384_DIGEST_LENGTH 48
#define CC_SHA512_DIGEST_LENGTH 64
#define CC_MD2_BLOCK_BYTES 64
#define CC_MD4_BLOCK_BYTES 64
#define CC_MD5_BLOCK_BYTES 64
#define CC_SHA1_BLOCK_BYTES 64
#define CC_SHA224_BLOCK_BYTES 64
#define CC_SHA256_BLOCK_BYTES 64
#define CC_SHA384_BLOCK_BYTES 128
#define CC_SHA512_BLOCK_BYTES 128
#define CC_MD2_BLOCK_LONG (CC_MD2_BLOCK_BYTES / 4)
#define CC_MD4_BLOCK_LONG (CC_MD4_BLOCK_BYTES / 4)
#define CC_MD5_BLOCK_LONG (CC_MD5_BLOCK_BYTES / 4)
#define CC_SHA1_BLOCK_LONG (CC_SHA1_BLOCK_BYTES / 4)

/* A digest in progress. What is in one is the library's. */
typedef struct CC_MD2state_st {
    int num;
    unsigned char data[CC_MD2_DIGEST_LENGTH];
    CC_LONG cksm[CC_MD2_BLOCK_LONG];
    CC_LONG state[CC_MD2_BLOCK_LONG];
} CC_MD2_CTX;
typedef struct CC_MD4state_st {
    CC_LONG A, B, C, D;
    CC_LONG Nl, Nh;
    CC_LONG data[CC_MD4_BLOCK_LONG];
    uint32_t num;
} CC_MD4_CTX;
typedef struct CC_MD5state_st {
    CC_LONG A, B, C, D;
    CC_LONG Nl, Nh;
    CC_LONG data[CC_MD5_BLOCK_LONG];
    int num;
} CC_MD5_CTX;
typedef struct CC_SHA1state_st {
    CC_LONG h0, h1, h2, h3, h4;
    CC_LONG Nl, Nh;
    CC_LONG data[CC_SHA1_BLOCK_LONG];
    int num;
} CC_SHA1_CTX;
typedef struct CC_SHA256state_st {
    CC_LONG count[2];
    CC_LONG hash[8];
    CC_LONG wbuf[16];
} CC_SHA256_CTX;
typedef struct CC_SHA512state_st {
    CC_LONG64 count[2];
    CC_LONG64 hash[8];
    CC_LONG64 wbuf[16];
} CC_SHA512_CTX;

__BEGIN_DECLS

/* The SHA-2 family. 224 and 384 are kept as 256 and 512 are. */
unsigned char *CC_SHA224(const void *data, CC_LONG size, unsigned char *digest);
int CC_SHA224_Init(CC_SHA256_CTX *);
int CC_SHA224_Update(CC_SHA256_CTX *, const void *data, CC_LONG size);
int CC_SHA224_Final(unsigned char *digest, CC_SHA256_CTX *);

unsigned char *CC_SHA256(const void *data, CC_LONG size, unsigned char *digest);
int CC_SHA256_Init(CC_SHA256_CTX *);
int CC_SHA256_Update(CC_SHA256_CTX *, const void *data, CC_LONG size);
int CC_SHA256_Final(unsigned char *digest, CC_SHA256_CTX *);

unsigned char *CC_SHA384(const void *data, CC_LONG size, unsigned char *digest);
int CC_SHA384_Init(CC_SHA512_CTX *);
int CC_SHA384_Update(CC_SHA512_CTX *, const void *data, CC_LONG size);
int CC_SHA384_Final(unsigned char *digest, CC_SHA512_CTX *);

unsigned char *CC_SHA512(const void *data, CC_LONG size, unsigned char *digest);
int CC_SHA512_Init(CC_SHA512_CTX *);
int CC_SHA512_Update(CC_SHA512_CTX *, const void *data, CC_LONG size);
int CC_SHA512_Final(unsigned char *digest, CC_SHA512_CTX *);

/* The older ones. */
unsigned char *CC_SHA1(const void *data, CC_LONG size, unsigned char *digest);
int CC_SHA1_Init(CC_SHA1_CTX *);
int CC_SHA1_Update(CC_SHA1_CTX *, const void *data, CC_LONG size);
int CC_SHA1_Final(unsigned char *digest, CC_SHA1_CTX *);

unsigned char *CC_MD5(const void *data, CC_LONG size, unsigned char *digest);
int CC_MD5_Init(CC_MD5_CTX *);
int CC_MD5_Update(CC_MD5_CTX *, const void *data, CC_LONG size);
int CC_MD5_Final(unsigned char *digest, CC_MD5_CTX *);

unsigned char *CC_MD4(const void *data, CC_LONG size, unsigned char *digest);
int CC_MD4_Init(CC_MD4_CTX *);
int CC_MD4_Update(CC_MD4_CTX *, const void *data, CC_LONG size);
int CC_MD4_Final(unsigned char *digest, CC_MD4_CTX *);

unsigned char *CC_MD2(const void *data, CC_LONG size, unsigned char *digest);
int CC_MD2_Init(CC_MD2_CTX *);
int CC_MD2_Update(CC_MD2_CTX *, const void *data, CC_LONG size);
int CC_MD2_Final(unsigned char *digest, CC_MD2_CTX *);

__END_DECLS

#endif
