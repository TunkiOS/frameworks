// Placeholder bodies for what GameSave declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GameSave/GameSave.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GameSave: %s is not implemented\n", name);
    abort();
}


@implementation GSSyncedDirectory
+ (nonnull GSSyncedDirectory *)openDirectoryForContainerIdentifier:(NSString * _Nullable)containerIdentifier { Stop(__func__); }
- (void)close { Stop(__func__); }
- (void)triggerPendingUploadWithCompletionHandler:(void (^ _Nonnull)(BOOL))completion { Stop(__func__); }
- (void)resolveConflictsWithVersion:(GSSyncedDirectoryVersion * _Nonnull)version { Stop(__func__); }
- (void)finishSyncingWithCompletionHandler:(void (^ _Nonnull)(void))completion { Stop(__func__); }
- (void)finishSyncing:(NSWindow * _Nonnull)statusDisplay completionHandler:(void (^ _Nonnull)(void))completion { Stop(__func__); }
- (GSSyncedDirectoryState *)directoryState { Stop(__func__); }
@end

@implementation GSSyncedDirectoryState
- (GSSyncState)state { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSArray<GSSyncedDirectoryVersion *> *)conflictedVersions { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation GSSyncedDirectoryVersion
- (BOOL)isLocal { Stop(__func__); }
- (NSString *)localizedNameOfSavingComputer { Stop(__func__); }
- (NSDate *)modifiedDate { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSString *)description { Stop(__func__); }
@end
