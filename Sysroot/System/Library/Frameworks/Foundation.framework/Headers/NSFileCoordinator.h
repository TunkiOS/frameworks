/* Reading and writing files that others may have open, each in turn. See
 * NSFileCoordinator in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FILECOORDINATOR_H
#define _SYSROOT_NS_FILECOORDINATOR_H

#include <Foundation/NSObject.h>
#include <Foundation/NSURL.h>

@class NSArray<ObjectType>, NSError, NSOperationQueue, NSSet<ObjectType>, NSString;
@protocol NSFilePresenter;

NS_ASSUME_NONNULL_BEGIN

/* What a reader needs. */
typedef NS_OPTIONS(NSUInteger, NSFileCoordinatorReadingOptions) {
    /* Presenters do not save first. */
    NSFileCoordinatorReadingWithoutChanges = 1UL << 0,
    NSFileCoordinatorReadingResolvesSymbolicLink = 1UL << 1,
    /* Nothing is downloaded. */
    NSFileCoordinatorReadingImmediatelyAvailableMetadataOnly = 1UL << 2,
    /* A copy in one file, a directory as an archive. */
    NSFileCoordinatorReadingForUploading = 1UL << 3
} NS_SWIFT_NAME(NSFileCoordinator.ReadingOptions);

/* What a writer is about to do. */
typedef NS_OPTIONS(NSUInteger, NSFileCoordinatorWritingOptions) {
    NSFileCoordinatorWritingForDeleting = 1UL << 0,
    NSFileCoordinatorWritingForMoving = 1UL << 1,
    NSFileCoordinatorWritingForMerging = 1UL << 2,
    NSFileCoordinatorWritingForReplacing = 1UL << 3,
    NSFileCoordinatorWritingContentIndependentMetadataOnly = 1UL << 4
} NS_SWIFT_NAME(NSFileCoordinator.WritingOptions);

/* One file, and what will be done with it. Its URL may change until the
 * access begins. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSFileAccessIntent : NSObject
+ (instancetype)readingIntentWithURL:(NSURL *)url options:(NSFileCoordinatorReadingOptions)options;
+ (instancetype)writingIntentWithURL:(NSURL *)url options:(NSFileCoordinatorWritingOptions)options;
@property (readonly, copy) NSURL *URL;
@end

FOUNDATION_EXPORT
@interface NSFileCoordinator : NSObject

/* Who is told of what happens to files. */
+ (void)addFilePresenter:(id<NSFilePresenter>)presenter;
+ (void)removeFilePresenter:(id<NSFilePresenter>)presenter;
@property (class, readonly, copy) NSArray<id<NSFilePresenter>> *filePresenters;

/* The presenter given is not told of what its own coordinator does. */
- (instancetype)initWithFilePresenter:(nullable id<NSFilePresenter>)presenter NS_DESIGNATED_INITIALIZER;
/* Coordinators of one purpose do not wait for each other. */
@property (copy) NSString *purposeIdentifier;

/* Waiting here, then doing the work in the block, which uses the URL it is
 * given. If there is an error the block is not called. */
- (void)coordinateReadingItemAtURL:(NSURL *)url
                           options:(NSFileCoordinatorReadingOptions)options
                             error:(NSError **)error
                        byAccessor:(void (NS_NOESCAPE ^)(NSURL *url))work
    NS_SWIFT_NAME(coordinate(readingItemAt:options:error:byAccessor:));
- (void)coordinateWritingItemAtURL:(NSURL *)url
                           options:(NSFileCoordinatorWritingOptions)options
                             error:(NSError **)error
                        byAccessor:(void (NS_NOESCAPE ^)(NSURL *url))work
    NS_SWIFT_NAME(coordinate(writingItemAt:options:error:byAccessor:));
- (void)coordinateReadingItemAtURL:(NSURL *)source
                           options:(NSFileCoordinatorReadingOptions)reading
                  writingItemAtURL:(NSURL *)destination
                           options:(NSFileCoordinatorWritingOptions)writing
                             error:(NSError **)error
                        byAccessor:(void (NS_NOESCAPE ^)(NSURL *source, NSURL *destination))work
    NS_SWIFT_NAME(coordinate(readingItemAt:options:writingItemAt:options:error:byAccessor:));
- (void)coordinateWritingItemAtURL:(NSURL *)first
                           options:(NSFileCoordinatorWritingOptions)firstOptions
                  writingItemAtURL:(NSURL *)second
                           options:(NSFileCoordinatorWritingOptions)secondOptions
                             error:(NSError **)error
                        byAccessor:(void (NS_NOESCAPE ^)(NSURL *first, NSURL *second))work
    NS_SWIFT_NAME(coordinate(writingItemAt:options:writingItemAt:options:error:byAccessor:));

/* Asking for many at once, to coordinate each in the block without a wait. */
- (void)prepareForReadingItemsAtURLs:(NSArray<NSURL *> *)sources
                             options:(NSFileCoordinatorReadingOptions)reading
                  writingItemsAtURLs:(NSArray<NSURL *> *)destinations
                             options:(NSFileCoordinatorWritingOptions)writing
                               error:(NSError **)error
                          byAccessor:(void (NS_NOESCAPE NS_SWIFT_NONSENDABLE ^)(void (NS_SWIFT_SENDABLE ^done)(void)))work
    NS_SWIFT_NAME(prepare(forReadingItemsAt:options:writingItemsAt:options:error:byAccessor:));

/* Without waiting: the block is called on the queue. */
- (void)coordinateAccessWithIntents:(NSArray<NSFileAccessIntent *> *)intents
                              queue:(NSOperationQueue *)queue
                         byAccessor:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))work
    NS_SWIFT_NAME(coordinate(with:queue:byAccessor:));

/* What the writer did, said so that presenters hear of it. */
- (void)itemAtURL:(NSURL *)url willMoveToURL:(NSURL *)destination;
- (void)itemAtURL:(NSURL *)url didMoveToURL:(NSURL *)destination;
- (void)itemAtURL:(NSURL *)url didChangeUbiquityAttributes:(NSSet<NSURLResourceKey> *)attributes;

- (void)cancel;

@end

NS_ASSUME_NONNULL_END

#endif
