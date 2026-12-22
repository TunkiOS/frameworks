// Placeholder bodies for what ScreenTime declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ScreenTime/ScreenTime.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ScreenTime: %s is not implemented\n", name);
    abort();
}


@implementation STScreenTimeConfiguration
- (BOOL)enforcesChildRestrictions { Stop(__func__); }
@end

@implementation STScreenTimeConfigurationObserver
- (nonnull instancetype)initWithUpdateQueue:(nonnull dispatch_queue_t)updateQueue { Stop(__func__); }
- (void)startObserving { Stop(__func__); }
- (void)stopObserving { Stop(__func__); }
- (STScreenTimeConfiguration *)configuration { Stop(__func__); }
@end

@implementation STWebHistory
- (nullable instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier profileIdentifier:(nullable STWebHistoryProfileIdentifier)profileIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)initWithProfileIdentifier:(nullable STWebHistoryProfileIdentifier)profileIdentifier { Stop(__func__); }
- (nullable instancetype)initWithBundleIdentifier:(nonnull NSString *)bundleIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)fetchHistoryDuringInterval:(nonnull NSDateInterval *)interval completionHandler:(nonnull void (^)(NSSet<NSURL *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchAllHistoryWithCompletionHandler:(nonnull void (^)(NSSet<NSURL *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)deleteHistoryForURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)deleteHistoryDuringInterval:(nonnull NSDateInterval *)interval { Stop(__func__); }
- (void)deleteAllHistory { Stop(__func__); }
@end

@implementation STWebpageController
- (BOOL)suppressUsageRecording { Stop(__func__); }
- (void)setSuppressUsageRecording:(BOOL)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
- (BOOL)URLIsPlayingVideo { Stop(__func__); }
- (void)setURLIsPlayingVideo:(BOOL)value { Stop(__func__); }
- (BOOL)URLIsPictureInPicture { Stop(__func__); }
- (void)setURLIsPictureInPicture:(BOOL)value { Stop(__func__); }
- (BOOL)URLIsBlocked { Stop(__func__); }
- (STWebHistoryProfileIdentifier)profileIdentifier { Stop(__func__); }
- (void)setProfileIdentifier:(STWebHistoryProfileIdentifier)value { Stop(__func__); }
- (BOOL)setBundleIdentifier:(nonnull NSString *)bundleIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end
