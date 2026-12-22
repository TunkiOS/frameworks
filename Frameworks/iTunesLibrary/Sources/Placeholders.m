// Placeholder bodies for what iTunesLibrary declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <iTunesLibrary/iTunesLibrary.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "iTunesLibrary: %s is not implemented\n", name);
    abort();
}


@implementation ITLibAlbum
- (NSString *)title { Stop(__func__); }
- (NSString *)sortTitle { Stop(__func__); }
- (BOOL)isCompilation { Stop(__func__); }
- (ITLibArtist *)artist { Stop(__func__); }
- (NSUInteger)discCount { Stop(__func__); }
- (NSUInteger)discNumber { Stop(__func__); }
- (NSInteger)rating { Stop(__func__); }
- (BOOL)isRatingComputed { Stop(__func__); }
- (BOOL)isGapless { Stop(__func__); }
- (NSUInteger)trackCount { Stop(__func__); }
- (NSString *)albumArtist { Stop(__func__); }
- (NSString *)sortAlbumArtist { Stop(__func__); }
- (NSNumber *)persistentID { Stop(__func__); }
@end

@implementation ITLibArtist
- (NSString *)name { Stop(__func__); }
- (NSString *)sortName { Stop(__func__); }
- (NSNumber *)persistentID { Stop(__func__); }
@end

@implementation ITLibArtwork
- (NSImage *)image { Stop(__func__); }
- (NSData *)imageData { Stop(__func__); }
- (ITLibArtworkFormat)imageDataFormat { Stop(__func__); }
@end

@implementation ITLibMediaEntity
- (NSNumber *)persistentID { Stop(__func__); }
- (nullable id)valueForProperty:(nonnull NSString *)property { Stop(__func__); }
- (void)enumerateValuesForProperties:(NSSet<NSString *> * _Nullable)properties usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, id _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateValuesExceptForProperties:(NSSet<NSString *> * _Nullable)properties usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, id _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
@end

@implementation ITLibMediaItem
- (NSString *)title { Stop(__func__); }
- (NSString *)sortTitle { Stop(__func__); }
- (ITLibArtist *)artist { Stop(__func__); }
- (NSString *)composer { Stop(__func__); }
- (NSString *)sortComposer { Stop(__func__); }
- (NSInteger)rating { Stop(__func__); }
- (BOOL)isRatingComputed { Stop(__func__); }
- (NSUInteger)startTime { Stop(__func__); }
- (NSUInteger)stopTime { Stop(__func__); }
- (ITLibAlbum *)album { Stop(__func__); }
- (NSString *)genre { Stop(__func__); }
- (NSString *)kind { Stop(__func__); }
- (ITLibMediaItemMediaKind)mediaKind { Stop(__func__); }
- (unsigned long long)fileSize { Stop(__func__); }
- (NSUInteger)size { Stop(__func__); }
- (NSUInteger)totalTime { Stop(__func__); }
- (NSUInteger)trackNumber { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (NSString *)description { Stop(__func__); }
- (ITLibMediaItemLyricsContentRating)lyricsContentRating { Stop(__func__); }
- (NSString *)contentRating { Stop(__func__); }
- (NSDate *)modifiedDate { Stop(__func__); }
- (NSDate *)addedDate { Stop(__func__); }
- (NSUInteger)bitrate { Stop(__func__); }
- (NSUInteger)sampleRate { Stop(__func__); }
- (NSUInteger)beatsPerMinute { Stop(__func__); }
- (NSUInteger)playCount { Stop(__func__); }
- (NSDate *)lastPlayedDate { Stop(__func__); }
- (ITLibMediaItemPlayStatus)playStatus { Stop(__func__); }
- (NSURL *)location { Stop(__func__); }
- (BOOL)hasArtworkAvailable { Stop(__func__); }
- (ITLibArtwork *)artwork { Stop(__func__); }
- (NSString *)comments { Stop(__func__); }
- (BOOL)isPurchased { Stop(__func__); }
- (BOOL)isCloud { Stop(__func__); }
- (BOOL)isDRMProtected { Stop(__func__); }
- (BOOL)isVideo { Stop(__func__); }
- (ITLibMediaItemVideoInfo *)videoInfo { Stop(__func__); }
- (NSDate *)releaseDate { Stop(__func__); }
- (NSUInteger)year { Stop(__func__); }
- (NSUInteger)fileType { Stop(__func__); }
- (NSUInteger)skipCount { Stop(__func__); }
- (NSDate *)skipDate { Stop(__func__); }
- (NSString *)voiceOverLanguage { Stop(__func__); }
- (NSInteger)volumeAdjustment { Stop(__func__); }
- (NSUInteger)volumeNormalizationEnergy { Stop(__func__); }
- (BOOL)isUserDisabled { Stop(__func__); }
- (NSString *)grouping { Stop(__func__); }
- (ITLibMediaItemLocationType)locationType { Stop(__func__); }
@end

@implementation ITLibMediaItemVideoInfo
- (NSString *)series { Stop(__func__); }
- (NSString *)sortSeries { Stop(__func__); }
- (NSUInteger)season { Stop(__func__); }
- (NSString *)episode { Stop(__func__); }
- (NSInteger)episodeOrder { Stop(__func__); }
- (BOOL)isHD { Stop(__func__); }
- (NSUInteger)videoWidth { Stop(__func__); }
- (NSUInteger)videoHeight { Stop(__func__); }
@end

@implementation ITLibPlaylist
- (NSString *)name { Stop(__func__); }
- (BOOL)isPrimary { Stop(__func__); }
- (NSNumber *)parentID { Stop(__func__); }
- (BOOL)isVisible { Stop(__func__); }
- (BOOL)isAllItemsPlaylist { Stop(__func__); }
- (NSArray<ITLibMediaItem *> *)items { Stop(__func__); }
- (ITLibDistinguishedPlaylistKind)distinguishedKind { Stop(__func__); }
- (ITLibPlaylistKind)kind { Stop(__func__); }
- (BOOL)isMaster { Stop(__func__); }
@end

@implementation ITLibrary
- (NSString *)applicationVersion { Stop(__func__); }
- (ITLibExportFeature)features { Stop(__func__); }
- (NSUInteger)apiMajorVersion { Stop(__func__); }
- (NSUInteger)apiMinorVersion { Stop(__func__); }
- (NSURL *)mediaFolderLocation { Stop(__func__); }
- (NSURL *)musicFolderLocation { Stop(__func__); }
- (BOOL)shouldShowContentRating { Stop(__func__); }
- (NSArray<ITLibMediaItem *> *)allMediaItems { Stop(__func__); }
- (NSArray<ITLibPlaylist *> *)allPlaylists { Stop(__func__); }
+ (nullable instancetype)libraryWithAPIVersion:(nonnull NSString *)requestedAPIVersion error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)libraryWithAPIVersion:(nonnull NSString *)requestedAPIVersion options:(ITLibInitOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithAPIVersion:(nonnull NSString *)requestedAPIVersion error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithAPIVersion:(nonnull NSString *)requestedAPIVersion options:(ITLibInitOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable ITLibArtwork *)artworkForMediaFile:(nonnull NSURL *)mediaFileURL { Stop(__func__); }
- (BOOL)reloadData { Stop(__func__); }
- (void)unloadData { Stop(__func__); }
@end
