/* zlib's compression: RFC 1950 (zlib), 1951 (deflate) and 1952 (gzip). See the
 * manual at https://zlib.net/manual.html. The version is macOS's. */
#ifndef _SYSROOT_ZLIB_H
#define _SYSROOT_ZLIB_H

#include <stdarg.h>
#include <stddef.h>
#include <sys/cdefs.h>
#include <sys/types.h>

#define ZLIB_VERSION "1.2.12"
#define ZLIB_VERNUM 0x12c0
#define ZLIB_VER_MAJOR 1
#define ZLIB_VER_MINOR 2
#define ZLIB_VER_REVISION 12
#define ZLIB_VER_SUBREVISION 0

/* zlib's names for the types it has. */
typedef unsigned char Byte;
typedef unsigned int uInt;
typedef unsigned long uLong;
typedef Byte Bytef;
typedef char charf;
typedef int intf;
typedef uInt uIntf;
typedef uLong uLongf;
typedef const void *voidpc;
typedef void *voidpf;
typedef void *voidp;
typedef size_t z_size_t;
typedef unsigned long z_crc_t;
#define z_off_t long
#define z_off64_t z_off_t

/* Results: good, and errors. */
#define Z_OK 0
#define Z_STREAM_END 1
#define Z_NEED_DICT 2
#define Z_ERRNO (-1)
#define Z_STREAM_ERROR (-2)
#define Z_DATA_ERROR (-3)
#define Z_MEM_ERROR (-4)
#define Z_BUF_ERROR (-5)
#define Z_VERSION_ERROR (-6)

/* How much to write out of what was taken in. */
#define Z_NO_FLUSH 0
#define Z_PARTIAL_FLUSH 1
#define Z_SYNC_FLUSH 2
#define Z_FULL_FLUSH 3
#define Z_FINISH 4
#define Z_BLOCK 5
#define Z_TREES 6

/* How to compress: how hard, by what, with how large a window and how much
 * memory; and what the data seems to be. */
#define Z_DEFAULT_COMPRESSION (-1)
#define Z_NO_COMPRESSION 0
#define Z_BEST_SPEED 1
#define Z_BEST_COMPRESSION 9
#define Z_DEFAULT_STRATEGY 0
#define Z_FILTERED 1
#define Z_HUFFMAN_ONLY 2
#define Z_RLE 3
#define Z_FIXED 4
#define Z_DEFLATED 8
#define MAX_WBITS 15
#define MAX_MEM_LEVEL 9
#define Z_BINARY 0
#define Z_TEXT 1
#define Z_ASCII Z_TEXT
#define Z_UNKNOWN 2
#define Z_NULL 0

/* A stream: what is read, what is written, how much so far, how to allocate
 * memory (null for malloc()), and a checksum of the data. */
struct internal_state;
typedef voidpf (*alloc_func)(voidpf, uInt count, uInt size);
typedef void (*free_func)(voidpf, voidpf);
typedef struct z_stream_s {
    Bytef *next_in;
    uInt avail_in;
    uLong total_in;
    Bytef *next_out;
    uInt avail_out;
    uLong total_out;
    char *msg;
    struct internal_state *state;
    alloc_func zalloc;
    free_func zfree;
    voidpf opaque;
    int data_type;
    uLong adler;
    uLong reserved;
} z_stream;
typedef z_stream *z_streamp;

/* What the header of a gzip file says. */
typedef struct gz_header_s {
    int text;
    uLong time;
    int xflags;
    int os;
    Bytef *extra;
    uInt extra_len;
    uInt extra_max;
    Bytef *name;
    uInt name_max;
    Bytef *comment;
    uInt comm_max;
    int hcrc;
    int done;
} gz_header;
typedef gz_header *gz_headerp;

/* A gzip file, open. */
struct gzFile_s {
    unsigned have;
    unsigned char *next;
    off_t pos;
};
typedef struct gzFile_s *gzFile;

/* Where inflateBack() gets its input and puts its output. */
typedef unsigned (*in_func)(void *, unsigned char **);
typedef int (*out_func)(void *, unsigned char *, unsigned);

__BEGIN_DECLS

const char *zlibVersion(void);
uLong zlibCompileFlags(void);
const char *zError(int);

/* Compressing. */
int deflateInit_(z_streamp, int level, const char *version, int stream_size);
int deflateInit2_(z_streamp, int level, int method, int window_bits, int memory_level, int strategy,
                  const char *version, int stream_size);
int deflate(z_streamp, int flush);
int deflateEnd(z_streamp);
int deflateReset(z_streamp);
int deflateResetKeep(z_streamp);
int deflateCopy(z_streamp destination, z_streamp source);
int deflateSetDictionary(z_streamp, const Bytef *, uInt size);
int deflateGetDictionary(z_streamp, Bytef *, uInt *size);
int deflateSetHeader(z_streamp, gz_headerp);
int deflateParams(z_streamp, int level, int strategy);
int deflateTune(z_streamp, int good_length, int lazy_length, int nice_length, int chain_length);
uLong deflateBound(z_streamp, uLong size);
int deflatePending(z_streamp, unsigned *bytes, int *bits);
int deflatePrime(z_streamp, int bits, int value);

/* Decompressing. */
int inflateInit_(z_streamp, const char *version, int stream_size);
int inflateInit2_(z_streamp, int window_bits, const char *version, int stream_size);
int inflate(z_streamp, int flush);
int inflateEnd(z_streamp);
int inflateReset(z_streamp);
int inflateReset2(z_streamp, int window_bits);
int inflateResetKeep(z_streamp);
int inflateCopy(z_streamp destination, z_streamp source);
int inflateSetDictionary(z_streamp, const Bytef *, uInt size);
int inflateGetDictionary(z_streamp, Bytef *, uInt *size);
int inflateGetHeader(z_streamp, gz_headerp);
int inflateSync(z_streamp);
int inflateSyncPoint(z_streamp);
int inflatePrime(z_streamp, int bits, int value);
long inflateMark(z_streamp);
int inflateUndermine(z_streamp, int);
int inflateValidate(z_streamp, int);
unsigned long inflateCodesUsed(z_streamp);

/* Decompressing with the program's functions for input and output. */
int inflateBackInit_(z_streamp, int window_bits, unsigned char *window, const char *version, int stream_size);
int inflateBack(z_streamp, in_func, void *, out_func, void *);
int inflateBackEnd(z_streamp);

/* All at once. The size of the destination becomes that of the result. */
int compress(Bytef *destination, uLongf *destination_size, const Bytef *source, uLong size);
int compress2(Bytef *destination, uLongf *destination_size, const Bytef *source, uLong size, int level);
uLong compressBound(uLong size);
int uncompress(Bytef *destination, uLongf *destination_size, const Bytef *source, uLong size);
int uncompress2(Bytef *destination, uLongf *destination_size, const Bytef *source, uLong *size);

/* Files. */
gzFile gzopen(const char *path, const char *mode);
gzFile gzdopen(int descriptor, const char *mode);
int gzbuffer(gzFile, unsigned size);
int gzsetparams(gzFile, int level, int strategy);
int gzread(gzFile, voidp, unsigned size);
z_size_t gzfread(voidp, z_size_t size, z_size_t count, gzFile);
int gzwrite(gzFile, voidpc, unsigned size);
z_size_t gzfwrite(voidpc, z_size_t size, z_size_t count, gzFile);
int gzprintf(gzFile, const char *, ...) __printflike(2, 3);
int gzvprintf(gzFile, const char *, va_list) __printflike(2, 0);
int gzputs(gzFile, const char *);
char *gzgets(gzFile, char *, int size);
int gzputc(gzFile, int);
int gzgetc(gzFile);
int gzgetc_(gzFile);
int gzungetc(int, gzFile);
int gzflush(gzFile, int flush);
z_off_t gzseek(gzFile, z_off_t, int from);
int gzrewind(gzFile);
z_off_t gztell(gzFile);
z_off_t gzoffset(gzFile);
int gzeof(gzFile);
int gzdirect(gzFile);
int gzclose(gzFile);
int gzclose_r(gzFile);
int gzclose_w(gzFile);
const char *gzerror(gzFile, int *);
void gzclearerr(gzFile);

/* Checksums: of data, with one of what came before; and of two pieces from
 * each one's. */
uLong adler32(uLong, const Bytef *, uInt size);
uLong adler32_z(uLong, const Bytef *, z_size_t size);
uLong adler32_combine(uLong, uLong, z_off_t second_size);
uLong crc32(uLong, const Bytef *, uInt size);
uLong crc32_z(uLong, const Bytef *, z_size_t size);
uLong crc32_combine(uLong, uLong, z_off_t second_size);
uLong crc32_combine_gen(z_off_t second_size);
uLong crc32_combine_op(uLong, uLong, uLong operation);
const z_crc_t *get_crc_table(void);

__END_DECLS

/* Starting a stream, with what tells the library which zlib.h the program
 * was compiled with. */
#define deflateInit(stream, level) deflateInit_((stream), (level), ZLIB_VERSION, (int)sizeof(z_stream))
#define deflateInit2(stream, level, method, window_bits, memory_level, strategy) \
    deflateInit2_((stream), (level), (method), (window_bits), (memory_level), (strategy), ZLIB_VERSION, \
                  (int)sizeof(z_stream))
#define inflateInit(stream) inflateInit_((stream), ZLIB_VERSION, (int)sizeof(z_stream))
#define inflateInit2(stream, window_bits) \
    inflateInit2_((stream), (window_bits), ZLIB_VERSION, (int)sizeof(z_stream))
#define inflateBackInit(stream, window_bits, window) \
    inflateBackInit_((stream), (window_bits), (window), ZLIB_VERSION, (int)sizeof(z_stream))

#endif
