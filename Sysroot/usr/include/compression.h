/* libcompression: whole buffers and streams, compressed and decompressed.
 * See "Compression" in Apple's documentation. */
#ifndef _SYSROOT_COMPRESSION_H
#define _SYSROOT_COMPRESSION_H

#include <sys/cdefs.h>
#include <os/availability.h>
#include <stddef.h>
#include <stdint.h>

#pragma clang assume_nonnull begin

__BEGIN_DECLS

typedef enum {
    COMPRESSION_LZ4 = 0x100, /* framed in blocks, which say how long they are */
    COMPRESSION_LZ4_RAW = 0x101,
    COMPRESSION_ZLIB = 0x205, /* deflate (RFC 1951), without a header */
    COMPRESSION_LZMA = 0x306, /* in an xz container */
    COMPRESSION_LZBITMAP = 0x702,
    COMPRESSION_LZFSE = 0x801,
    COMPRESSION_BROTLI = 0xB02
} compression_algorithm;

/* A buffer at once: the bytes written, or 0 if they do not fit or are not
 * the algorithm's. The work area may be null. */
size_t compression_encode_scratch_buffer_size(compression_algorithm algorithm) API_AVAILABLE(macos(10.11), ios(9.0));
size_t compression_encode_buffer(uint8_t *_SYSROOT_RESTRICT output, size_t capacity,
                                 const uint8_t *_SYSROOT_RESTRICT input, size_t size,
                                 void *_SYSROOT_RESTRICT _Nullable work, compression_algorithm algorithm)
    API_AVAILABLE(macos(10.11), ios(9.0));
size_t compression_decode_scratch_buffer_size(compression_algorithm algorithm) API_AVAILABLE(macos(10.11), ios(9.0));
size_t compression_decode_buffer(uint8_t *_SYSROOT_RESTRICT output, size_t capacity,
                                 const uint8_t *_SYSROOT_RESTRICT input, size_t size,
                                 void *_SYSROOT_RESTRICT _Nullable work, compression_algorithm algorithm)
    API_AVAILABLE(macos(10.11), ios(9.0));

/* A piece at a time: the caller sets where to read and write next, and each
 * call moves them on. */
typedef struct {
    uint8_t *dst_ptr;
    size_t dst_size;
    const uint8_t *src_ptr;
    size_t src_size;
    void *_Nullable state;
} compression_stream;

typedef enum {
    COMPRESSION_STREAM_ENCODE = 0,
    COMPRESSION_STREAM_DECODE = 1
} compression_stream_operation;

/* That no input follows what the stream has. */
typedef enum {
    COMPRESSION_STREAM_FINALIZE = 1
} compression_stream_flags;

typedef enum {
    COMPRESSION_STATUS_OK = 0,
    COMPRESSION_STATUS_ERROR = -1,
    COMPRESSION_STATUS_END = 1
} compression_status;

compression_status compression_stream_init(compression_stream *stream, compression_stream_operation operation,
                                           compression_algorithm algorithm) API_AVAILABLE(macos(10.11), ios(9.0));
compression_status compression_stream_process(compression_stream *stream, int flags) API_AVAILABLE(macos(10.11), ios(9.0));
compression_status compression_stream_destroy(compression_stream *stream) API_AVAILABLE(macos(10.11), ios(9.0));

__END_DECLS

#pragma clang assume_nonnull end

#endif
