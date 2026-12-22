// Placeholder bodies for what MediaLibrary declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaLibrary/MediaLibrary.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaLibrary: %s is not implemented\n", name);
    abort();
}


@implementation MLMediaGroup
- (MLMediaLibrary *)mediaLibrary { Stop(__func__); }
- (MLMediaGroup *)parent { Stop(__func__); }
- (NSString *)mediaSourceIdentifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)typeIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,id> *)attributes { Stop(__func__); }
- (NSArray<MLMediaGroup *> *)childGroups { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (NSImage *)iconImage { Stop(__func__); }
- (NSArray<MLMediaObject *> *)mediaObjects { Stop(__func__); }
@end

@implementation MLMediaLibrary
- (nonnull instancetype)initWithOptions:(nonnull NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSDictionary<NSString *,MLMediaSource *> *)mediaSources { Stop(__func__); }
@end

@implementation MLMediaObject
- (MLMediaLibrary *)mediaLibrary { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)mediaSourceIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,id> *)attributes { Stop(__func__); }
- (MLMediaType)mediaType { Stop(__func__); }
- (NSString *)contentType { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSURL *)originalURL { Stop(__func__); }
- (NSUInteger)fileSize { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (NSURL *)thumbnailURL { Stop(__func__); }
- (NSImage *)artworkImage { Stop(__func__); }
@end

@implementation MLMediaSource
- (MLMediaLibrary *)mediaLibrary { Stop(__func__); }
- (NSString *)mediaSourceIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,id> *)attributes { Stop(__func__); }
- (MLMediaGroup *)rootMediaGroup { Stop(__func__); }
- (nullable MLMediaGroup *)mediaGroupForIdentifier:(nonnull NSString *)mediaGroupIdentifier { Stop(__func__); }
- (nonnull NSDictionary<NSString *,MLMediaGroup *> *)mediaGroupsForIdentifiers:(nonnull NSArray<NSString *> *)mediaGroupIdentifiers { Stop(__func__); }
- (nullable MLMediaObject *)mediaObjectForIdentifier:(nonnull NSString *)mediaObjectIdentifier { Stop(__func__); }
- (nonnull NSDictionary<NSString *,MLMediaObject *> *)mediaObjectsForIdentifiers:(nonnull NSArray<NSString *> *)mediaObjectIdentifiers { Stop(__func__); }
@end
