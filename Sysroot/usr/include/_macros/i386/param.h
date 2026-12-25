/* Function-like macros of <i386/param.h>: the BSD unit conversions between
 * bytes, memory pages ("clicks") and device blocks. */
#ifndef _SYSROOT_MACROS_I386_PARAM_H_
#define _SYSROOT_MACROS_I386_PARAM_H_

/* Round p up to the machine's storage alignment. */
#define ALIGN(p) __DARWIN_ALIGN(p)

/* Clicks and segments are the same unit here. */
#define ctos(x) (x)
#define stoc(x) (x)

/* Clicks to device blocks and back; a click is the larger. */
#define ctod(x) ((x) << (PGSHIFT - DEV_BSHIFT))
#define dtoc(x) ((x) >> (PGSHIFT - DEV_BSHIFT))

/* Device blocks to bytes. */
#define dtob(x) ((x) << DEV_BSHIFT)

/* Clicks to bytes, and bytes to the clicks that hold them. */
#define ctob(x) ((x) << PGSHIFT)
#define btoc(x) (((unsigned)(x) + NBPG - 1) / NBPG)

/* Bytes to blocks of a device and back, for the block size given. */
#define btodb(bytes, devBlockSize) ((unsigned)(bytes) / (unsigned)(devBlockSize))
#define dbtob(db, devBlockSize) ((unsigned)(db) * (unsigned)(devBlockSize))

/* A block number of the block device as a file system block number. */
#define bdbtofsb(bn) ((bn) / (int)btodb(BLKDEV_IOSIZE, DEV_BSIZE))

#endif
