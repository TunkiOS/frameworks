#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GSSyncState : NSInteger;
typedef enum GSSyncState GSSyncState;

enum GSSyncState : NSInteger {
    GSSyncStateReady,
    GSSyncStateOffline,
    GSSyncStateLocal,
    GSSyncStateSyncing,
    GSSyncStateConflicted,
    GSSyncStateError,
    GSSyncStateClosed
};

@interface GSSyncedDirectoryVersion : NSObject
@property (readonly) BOOL isLocal;
@property (readonly, nonnull) NSString *localizedNameOfSavingComputer;
@property (readonly, nonnull) NSDate *modifiedDate;
@property (readonly, nonnull) NSURL *url;
@property (readonly, nonnull) NSString *description;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
@end

@interface GSSyncedDirectoryState : NSObject
@property (readonly) GSSyncState state;
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSArray<GSSyncedDirectoryVersion *> *conflictedVersions;
@property (readonly, nullable) NSError *error;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
@end

@interface GSSyncedDirectory : NSObject
+ (nonnull GSSyncedDirectory *)openDirectoryForContainerIdentifier:(NSString * _Nullable)containerIdentifier;
- (void)close;
- (void)triggerPendingUploadWithCompletionHandler:(void (^ _Nonnull)(BOOL))completion;
- (void)resolveConflictsWithVersion:(GSSyncedDirectoryVersion * _Nonnull)version;
- (void)finishSyncingWithCompletionHandler:(void (^ _Nonnull)(void))completion;
- (void)finishSyncing:(NSWindow * _Nonnull)statusDisplay completionHandler:(void (^ _Nonnull)(void))completion;
@property (readonly, nonnull) GSSyncedDirectoryState *directoryState;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
