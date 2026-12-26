/* What shows a file or a directory, and is told of what others do to it. See
 * NSFilePresenter in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FILEPRESENTER_H
#define _SYSROOT_NS_FILEPRESENTER_H

#include <Foundation/NSObject.h>
#include <Foundation/NSURL.h>

@class NSError, NSFileVersion, NSOperationQueue, NSSet<ObjectType>;

NS_ASSUME_NONNULL_BEGIN

@protocol NSFilePresenter <NSObject>

/* The file, and the queue on which the methods below are called. */
@property (nullable, readonly, copy) NSURL *presentedItemURL;
@property (readonly, retain) NSOperationQueue *presentedItemOperationQueue;

@optional

/* The file that this one goes with, for a sandboxed app. */
@property (nullable, readonly, copy) NSURL *primaryPresentedItemURL;

/* Someone waits to read or write: they go on when the block is called, and
 * the block given to it is called when they are done. */
- (void)relinquishPresentedItemToReader:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^_Nullable again)(void)))go;
- (void)relinquishPresentedItemToWriter:(void (NS_SWIFT_SENDABLE ^)(void (NS_SWIFT_SENDABLE ^_Nullable again)(void)))go;
- (void)savePresentedItemChangesWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done;
- (void)accommodatePresentedItemDeletionWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done;
- (void)accommodatePresentedItemEvictionWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done;

/* What became of the file, */
- (void)presentedItemDidChange;
- (void)presentedItemDidMoveToURL:(NSURL *)url;
@property (readonly, strong) NSSet<NSURLResourceKey> *observedPresentedItemUbiquityAttributes;
- (void)presentedItemDidChangeUbiquityAttributes:(NSSet<NSURLResourceKey> *)attributes;
- (void)presentedItemDidGainVersion:(NSFileVersion *)version;
- (void)presentedItemDidLoseVersion:(NSFileVersion *)version;
- (void)presentedItemDidResolveConflictVersion:(NSFileVersion *)version
    NS_SWIFT_NAME(presentedItemDidResolveConflict(_:));

/* and of what is in the directory. */
- (void)accommodatePresentedSubitemDeletionAtURL:(NSURL *)url
                               completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done;
- (void)presentedSubitemDidAppearAtURL:(NSURL *)url;
- (void)presentedSubitemDidChangeAtURL:(NSURL *)url;
- (void)presentedSubitemAtURL:(NSURL *)url didMoveToURL:(NSURL *)destination;
- (void)presentedSubitemAtURL:(NSURL *)url didGainVersion:(NSFileVersion *)version;
- (void)presentedSubitemAtURL:(NSURL *)url didLoseVersion:(NSFileVersion *)version;
- (void)presentedSubitemAtURL:(NSURL *)url didResolveConflictVersion:(NSFileVersion *)version
    NS_SWIFT_NAME(presentedSubitem(at:didResolve:));

@end

NS_ASSUME_NONNULL_END

#endif
