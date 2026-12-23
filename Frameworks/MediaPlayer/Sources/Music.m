#import "Internal.h"

// iOS's music player, for a device without a music library: nothing is playing, and nothing can be queued. macOS never had it.
#if !TARGET_OS_OSX

const NSNotificationName MPMusicPlayerControllerPlaybackStateDidChangeNotification = @"MPMusicPlayerControllerPlaybackStateDidChangeNotification";
const NSNotificationName MPMusicPlayerControllerNowPlayingItemDidChangeNotification = @"MPMusicPlayerControllerNowPlayingItemDidChangeNotification";
NSString *const MPMusicPlayerControllerQueueDidChangeNotification = @"MPMusicPlayerControllerQueueDidChangeNotification";
const NSNotificationName MPMusicPlayerControllerVolumeDidChangeNotification = @"MPMusicPlayerControllerVolumeDidChangeNotification";

@interface MPMusicPlayerControllerQueue ()
- (instancetype)initPrivately;
@end
@implementation MPMusicPlayerControllerQueue
- (instancetype)initPrivately { return [super init]; }
- (NSArray<MPMediaItem *> *)items { return @[]; }
@end
@implementation MPMusicPlayerControllerMutableQueue
- (void)insertQueueDescriptor:(MPMusicPlayerQueueDescriptor *)descriptor afterItem:(MPMediaItem *)item {}
- (void)removeItem:(MPMediaItem *)item {}
@end

@interface MPMusicPlayerController () <MPSystemMusicPlayerController>
@end

@implementation MPMusicPlayerController
@synthesize currentPlaybackTime = _currentPlaybackTime, currentPlaybackRate = _currentPlaybackRate;
- (instancetype)initPrivately {
    if ((self = [super init])) _volume = 1;
    return self;
}
+ (MPMusicPlayerController *)applicationMusicPlayer {
    static MPMusicPlayerController *player;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ player = [[MPMusicPlayerController alloc] initPrivately]; });
    return player;
}
+ (MPMusicPlayerApplicationController *)applicationQueuePlayer {
    static MPMusicPlayerApplicationController *player;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ player = [[MPMusicPlayerApplicationController alloc] initPrivately]; });
    return player;
}
+ (MPMusicPlayerController<MPSystemMusicPlayerController> *)systemMusicPlayer {
    static MPMusicPlayerController<MPSystemMusicPlayerController> *player;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ player = [[MPMusicPlayerController alloc] initPrivately]; });
    return player;
}
+ (MPMusicPlayerController *)iPodMusicPlayer { return self.systemMusicPlayer; }
- (MPMusicPlaybackState)playbackState { return MPMusicPlaybackStateStopped; }
- (MPMediaItem *)nowPlayingItem { return nil; }
- (void)setNowPlayingItem:(MPMediaItem *)item {}
- (NSUInteger)indexOfNowPlayingItem { return NSNotFound; }
- (void)setQueueWithQuery:(MPMediaQuery *)query {}
- (void)setQueueWithItemCollection:(MPMediaItemCollection *)collection {}
- (void)setQueueWithStoreIDs:(NSArray<NSString *> *)identifiers {}
- (void)setQueueWithDescriptor:(MPMusicPlayerQueueDescriptor *)descriptor {}
- (void)prependQueueDescriptor:(MPMusicPlayerQueueDescriptor *)descriptor {}
- (void)appendQueueDescriptor:(MPMusicPlayerQueueDescriptor *)descriptor {}
- (void)openToPlayQueueDescriptor:(MPMusicPlayerQueueDescriptor *)descriptor {}
- (void)prepareToPlayWithCompletionHandler:(void (^)(NSError *))completion {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{ completion([NSError errorWithDomain:MPErrorDomain code:MPErrorNotFound userInfo:nil]); });
}
- (void)skipToNextItem {}
- (void)skipToBeginning {}
- (void)skipToPreviousItem {}
- (void)beginGeneratingPlaybackNotifications {}
- (void)endGeneratingPlaybackNotifications {}
- (void)prepareToPlay {}
- (BOOL)isPreparedToPlay { return NO; }
- (void)play {}
- (void)pause {}
- (void)stop {}
- (void)beginSeekingForward {}
- (void)beginSeekingBackward {}
- (void)endSeeking {}
@end

@implementation MPMusicPlayerApplicationController
/// There is no queue to change.
- (void)performQueueTransaction:(void (^)(MPMusicPlayerControllerMutableQueue *))transaction
              completionHandler:(void (^)(MPMusicPlayerControllerQueue *, NSError *))completion {
    if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion([[MPMusicPlayerControllerQueue alloc] initPrivately], [NSError errorWithDomain:MPErrorDomain code:MPErrorNotFound userInfo:nil]); });
}
@end
#endif
