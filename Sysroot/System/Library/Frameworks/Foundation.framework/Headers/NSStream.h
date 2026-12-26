/* Bytes read or written as they come. See NSStream, NSInputStream and
 * NSOutputStream in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_STREAM_H
#define _SYSROOT_NS_STREAM_H

#include <Foundation/NSObject.h>
#include <Foundation/NSRunLoop.h>

@class NSData, NSError, NSHost, NSInputStream, NSOutputStream, NSString, NSURL;
@protocol NSStreamDelegate;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, NSStreamStatus) {
    NSStreamStatusNotOpen = 0,
    NSStreamStatusOpening = 1,
    NSStreamStatusOpen = 2,
    NSStreamStatusReading = 3,
    NSStreamStatusWriting = 4,
    NSStreamStatusAtEnd = 5,
    NSStreamStatusClosed = 6,
    NSStreamStatusError = 7
} NS_SWIFT_NAME(Stream.Status);

typedef NS_OPTIONS(NSUInteger, NSStreamEvent) {
    NSStreamEventNone = 0,
    NSStreamEventOpenCompleted = 1UL << 0,
    NSStreamEventHasBytesAvailable = 1UL << 1,
    NSStreamEventHasSpaceAvailable = 1UL << 2,
    NSStreamEventErrorOccurred = 1UL << 3,
    NSStreamEventEndEncountered = 1UL << 4
} NS_SWIFT_NAME(Stream.Event);

typedef NSString *NSStreamPropertyKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(Stream.PropertyKey);
FOUNDATION_EXPORT const NSStreamPropertyKey NSStreamFileCurrentOffsetKey;
FOUNDATION_EXPORT const NSStreamPropertyKey NSStreamDataWrittenToMemoryStreamKey;

FOUNDATION_EXPORT NS_SWIFT_NAME(Stream)
@interface NSStream : NSObject

- (void)open;
- (void)close;
@property (nullable, assign) id<NSStreamDelegate> delegate;
@property (readonly) NSStreamStatus streamStatus;
@property (nullable, readonly, copy) NSError *streamError;
- (nullable id)propertyForKey:(NSStreamPropertyKey)key;
- (BOOL)setProperty:(nullable id)property forKey:(NSStreamPropertyKey)key;

/* The delegate is told from the run loop. */
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;

@end

/* Both ways of a connection, */
@interface NSStream (NSSocketStreamCreationExtensions)
+ (void)getStreamsToHostWithName:(NSString *)name
                            port:(NSInteger)port
                     inputStream:(NSInputStream *_Nullable *_Nullable)input
                    outputStream:(NSOutputStream *_Nullable *_Nullable)output;
+ (void)getStreamsToHost:(NSHost *)host
                    port:(NSInteger)port
             inputStream:(NSInputStream *_Nullable *_Nullable)input
            outputStream:(NSOutputStream *_Nullable *_Nullable)output;
@end
/* and two streams of which one gives what the other is given. */
@interface NSStream (NSStreamBoundPairCreationExtensions)
+ (void)getBoundStreamsWithBufferSize:(NSUInteger)size
                          inputStream:(NSInputStream *_Nullable *_Nullable)input
                         outputStream:(NSOutputStream *_Nullable *_Nullable)output;
@end

FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE NS_SWIFT_NAME(InputStream)
@interface NSInputStream : NSStream

- (instancetype)initWithData:(NSData *)data NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithURL:(NSURL *)url NS_DESIGNATED_INITIALIZER;

/* How many bytes were read: 0 at the end, -1 for an error. */
- (NSInteger)read:(uint8_t *)buffer maxLength:(NSUInteger)size;
/* The bytes at hand, without a copy, if the stream can. */
- (BOOL)getBuffer:(uint8_t *_Nullable *_Nonnull)buffer length:(NSUInteger *)length;
@property (readonly) BOOL hasBytesAvailable;

@end

@interface NSInputStream (NSInputStreamExtensions)
- (nullable instancetype)initWithFileAtPath:(NSString *)path;
+ (nullable instancetype)inputStreamWithData:(NSData *)data;
+ (nullable instancetype)inputStreamWithURL:(NSURL *)url;
+ (nullable instancetype)inputStreamWithFileAtPath:(NSString *)path;
@end

FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE NS_SWIFT_NAME(OutputStream)
@interface NSOutputStream : NSStream

- (instancetype)initToMemory NS_DESIGNATED_INITIALIZER;
- (instancetype)initToBuffer:(uint8_t *)buffer capacity:(NSUInteger)size NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithURL:(NSURL *)url append:(BOOL)append NS_DESIGNATED_INITIALIZER;

- (NSInteger)write:(const uint8_t *)bytes maxLength:(NSUInteger)length;
@property (readonly) BOOL hasSpaceAvailable;

@end

@interface NSOutputStream (NSOutputStreamExtensions)
- (nullable instancetype)initToFileAtPath:(NSString *)path append:(BOOL)append;
+ (instancetype)outputStreamToMemory;
+ (nullable instancetype)outputStreamWithURL:(NSURL *)url append:(BOOL)append;
+ (instancetype)outputStreamToFileAtPath:(NSString *)path append:(BOOL)append;
@end

NS_SWIFT_NAME(StreamDelegate)
@protocol NSStreamDelegate <NSObject>
@optional
- (void)stream:(NSStream *)stream handleEvent:(NSStreamEvent)event;
@end

NS_ASSUME_NONNULL_END

#endif
