#import <BackgroundAssets/BackgroundAssets.h>

// What the classes share, and the functions of Bridge.swift.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

/// A list of downloads by their unique identifiers. The caller makes sure that it is used by one thread at a time.
extern HIDDEN id BANewDownloads(void) NS_RETURNS_RETAINED;
// These are codes of BAErrorDomain, or 0.
extern HIDDEN NSInteger BASchedule(id downloads, NSString *identifier, NSInteger priority, BOOL isEssential);
extern HIDDEN NSInteger BAStartForeground(id downloads, NSString *identifier, NSInteger priority, BOOL isEssential);
extern HIDDEN NSInteger BARemove(id downloads, NSString *identifier);
/// The one that is to start now, or nil.
extern HIDDEN NSString *BANext(id downloads) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<NSString *> *BAIdentifiers(id downloads) NS_RETURNS_RETAINED;

@interface BADownload ()
@property (readwrite, nonatomic) BADownloadState state;
/// What to load.
@property (readonly, nonatomic) NSURLRequest *request;
@property (readonly, nonatomic) NSUInteger fileSize;
- (instancetype)initWithIdentifier:(NSString *)identifier request:(NSURLRequest *)request essential:(BOOL)essential fileSize:(NSUInteger)fileSize
                             group:(NSString *)group priority:(BADownloaderPriority)priority;
@end

@interface BAAssetPackManifest ()
/// A manifest without asset packs.
- (instancetype)initEmpty;
@end
