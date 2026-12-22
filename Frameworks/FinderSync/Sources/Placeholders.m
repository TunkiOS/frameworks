// Placeholder bodies for what FinderSync declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <FinderSync/FinderSync.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "FinderSync: %s is not implemented\n", name);
    abort();
}


@implementation FIFinderSync
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation FIFinderSyncController
+ (nonnull instancetype)defaultController { Stop(__func__); }
- (NSSet<NSURL *> *)directoryURLs { Stop(__func__); }
- (void)setDirectoryURLs:(NSSet<NSURL *> *)value { Stop(__func__); }
- (void)setBadgeImage:(nonnull NSImage *)image label:(nullable NSString *)label forBadgeIdentifier:(nonnull NSString *)badgeID { Stop(__func__); }
- (void)setBadgeIdentifier:(nonnull NSString *)badgeID forURL:(nonnull NSURL *)url { Stop(__func__); }
- (nullable NSURL *)targetedURL { Stop(__func__); }
- (nullable NSArray<NSURL *> *)selectedItemURLs { Stop(__func__); }
- (nullable NSDate *)lastUsedDateForItemWithURL:(nonnull NSURL *)itemURL { Stop(__func__); }
- (void)setLastUsedDate:(nonnull NSDate *)lastUsedDate forItemWithURL:(nonnull NSURL *)itemURL completion:(nonnull void (^)(NSError * _Nonnull))completion { Stop(__func__); }
- (nullable NSData *)tagDataForItemWithURL:(nonnull NSURL *)itemURL { Stop(__func__); }
- (void)setTagData:(nullable NSData *)tagData forItemWithURL:(nonnull NSURL *)itemURL completion:(nonnull void (^)(NSError * _Nonnull))completion { Stop(__func__); }
+ (BOOL)isExtensionEnabled { Stop(__func__); }
+ (void)showExtensionManagementInterface { Stop(__func__); }
@end
