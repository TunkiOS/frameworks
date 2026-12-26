/* bzip2's compression. See "Programming with libbzip2" in the manual at
 * https://sourceware.org/bzip2/docs.html. */
#ifndef _SYSROOT_BZLIB_H
#define _SYSROOT_BZLIB_H

#include <stdio.h>
#include <sys/cdefs.h>

/* What to do: go on, end the block, or end the stream. */
#define BZ_RUN 0
#define BZ_FLUSH 1
#define BZ_FINISH 2

/* Results: done or in progress, and errors. */
#define BZ_OK 0
#define BZ_RUN_OK 1
#define BZ_FLUSH_OK 2
#define BZ_FINISH_OK 3
#define BZ_STREAM_END 4
#define BZ_SEQUENCE_ERROR (-1)
#define BZ_PARAM_ERROR (-2)
#define BZ_MEM_ERROR (-3)
#define BZ_DATA_ERROR (-4)
#define BZ_DATA_ERROR_MAGIC (-5)
#define BZ_IO_ERROR (-6)
#define BZ_UNEXPECTED_EOF (-7)
#define BZ_OUTBUFF_FULL (-8)
#define BZ_CONFIG_ERROR (-9)

/* What is read, what is written, how much so far (64 bits, in halves), and
 * how to allocate memory: null for malloc(). */
typedef struct {
    char *next_in;
    unsigned int avail_in;
    unsigned int total_in_lo32;
    unsigned int total_in_hi32;
    char *next_out;
    unsigned int avail_out;
    unsigned int total_out_lo32;
    unsigned int total_out_hi32;
    void *state;
    void *(*bzalloc)(void *, int count, int size);
    void (*bzfree)(void *, void *);
    void *opaque;
} bz_stream;

/* A file, and how many bytes past a stream's end reading may have taken. */
typedef void BZFILE;
#define BZ_MAX_UNUSED 5000

__BEGIN_DECLS

/* A stream in memory, a piece at a time. */
int BZ2_bzCompressInit(bz_stream *, int block_size, int verbosity, int work_factor);
int BZ2_bzCompress(bz_stream *, int action);
int BZ2_bzCompressEnd(bz_stream *);
int BZ2_bzDecompressInit(bz_stream *, int verbosity, int small);
int BZ2_bzDecompress(bz_stream *);
int BZ2_bzDecompressEnd(bz_stream *);

/* All at once. */
int BZ2_bzBuffToBuffCompress(char *destination, unsigned int *destination_size, char *source, unsigned int size,
                             int block_size, int verbosity, int work_factor);
int BZ2_bzBuffToBuffDecompress(char *destination, unsigned int *destination_size, char *source, unsigned int size,
                               int small, int verbosity);

/* Streams in a FILE. The first argument gets the result. */
BZFILE *BZ2_bzReadOpen(int *, FILE *, int verbosity, int small, void *unused, int unused_size);
int BZ2_bzRead(int *, BZFILE *, void *buffer, int size);
void BZ2_bzReadGetUnused(int *, BZFILE *, void **unused, int *unused_size);
void BZ2_bzReadClose(int *, BZFILE *);
BZFILE *BZ2_bzWriteOpen(int *, FILE *, int block_size, int verbosity, int work_factor);
void BZ2_bzWrite(int *, BZFILE *, void *buffer, int size);
void BZ2_bzWriteClose(int *, BZFILE *, int abandon, unsigned int *read, unsigned int *written);
void BZ2_bzWriteClose64(int *, BZFILE *, int abandon, unsigned int *read_low, unsigned int *read_high,
                        unsigned int *written_low, unsigned int *written_high);

/* Files as with stdio's functions. */
BZFILE *BZ2_bzopen(const char *path, const char *mode);
BZFILE *BZ2_bzdopen(int descriptor, const char *mode);
int BZ2_bzread(BZFILE *, void *buffer, int size);
int BZ2_bzwrite(BZFILE *, void *buffer, int size);
int BZ2_bzflush(BZFILE *);
void BZ2_bzclose(BZFILE *);
const char *BZ2_bzerror(BZFILE *, int *);
const char *BZ2_bzlibVersion(void);

__END_DECLS

#endif
