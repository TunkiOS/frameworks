// The constants ShazamKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ShazamKit/ShazamKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

const NSErrorDomain SHErrorDomain = @"com.apple.ShazamKit";
const SHMediaItemProperty _Nonnull SHMediaItemAppleMusicID = @"sh_appleMusicID";
const SHMediaItemProperty _Nonnull SHMediaItemAppleMusicURL = @"sh_appleMusicURL";
const SHMediaItemProperty _Nonnull SHMediaItemArtist = @"sh_artist";
const SHMediaItemProperty _Nonnull SHMediaItemArtworkURL = @"sh_artworkURL";
const SHMediaItemProperty _Nonnull SHMediaItemConfidence = @"sh_confidence";
const SHMediaItemProperty _Nonnull SHMediaItemCreationDate = @"sh_creationDate";
const SHMediaItemProperty _Nonnull SHMediaItemExplicitContent = @"sh_explicitContent";
const SHMediaItemProperty _Nonnull SHMediaItemFrequencySkew = @"sh_frequencySkew";
const SHMediaItemProperty SHMediaItemFrequencySkewRanges = @"sh_frequencySkewRanges";
const SHMediaItemProperty _Nonnull SHMediaItemGenres = @"sh_genres";
const SHMediaItemProperty _Nonnull SHMediaItemISRC = @"sh_isrc";
const SHMediaItemProperty _Nonnull SHMediaItemMatchOffset = @"sh_matchOffset";
const SHMediaItemProperty _Nonnull SHMediaItemShazamID = @"sh_shazamID";
const SHMediaItemProperty _Nonnull SHMediaItemSubtitle = @"sh_subtitle";
const SHMediaItemProperty SHMediaItemTimeRanges = @"sh_timeRanges";
const SHMediaItemProperty _Nonnull SHMediaItemTitle = @"sh_title";
const SHMediaItemProperty _Nonnull SHMediaItemVideoURL = @"sh_videoURL";
const SHMediaItemProperty _Nonnull SHMediaItemWebURL = @"sh_webURL";
