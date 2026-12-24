// The objects of AVFoundationCF: Objective-C ones that stand for Core Foundation types, each over an object of AVFoundation.
#import <AVFoundationCF/AVFoundationCF.h>
#import <AVFoundation/AVFoundation.h>
#import <os/lock.h>

__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");

// Apple's SDK has no header for the registration of types. This is the record as the portable Core Foundation lays it out.
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);

typedef struct {
    CFIndex version;
    const char *className;
    // The functions of a type, none of which is called for an Objective-C object.
    void *functions[10];
} RuntimeClass;

static CFTypeID TypeNamed(const char *name, CFTypeID *type) {
    static os_unfair_lock lock = OS_UNFAIR_LOCK_INIT;
    os_unfair_lock_lock(&lock);
    if (!*type) {
        // The runtime keeps the record for good.
        RuntimeClass *record = calloc(1, sizeof *record);
        record->className = name;
        *type = _CFRuntimeRegisterClass(record);
    }
    CFTypeID result = *type;
    os_unfair_lock_unlock(&lock);
    return result;
}

__attribute__((visibility("hidden")))
@interface AVCFXObject : NSObject
/// Where the object tells of what happens to it.
@property (nonatomic, readonly, nullable) dispatch_queue_t queue;
+ (CFTypeID)typeID;
@end

__attribute__((visibility("hidden")))
@interface AVCFXAsset : AVCFXObject
@property (nonatomic, readonly) AVURLAsset *asset;
@end

__attribute__((visibility("hidden")))
@interface AVCFXItem : AVCFXObject
@property (nonatomic, readonly) AVPlayerItem *item;
@end

__attribute__((visibility("hidden")))
@interface AVCFXPlayer : AVCFXObject
@property (nonatomic, readonly) AVPlayer *player;
@end

@implementation AVCFXObject

- (instancetype)initWithQueue:(dispatch_queue_t)queue {
    if ((self = [super init])) _queue = queue;
    return self;
}
+ (CFTypeID)typeID { return 0; }
// QUIRK: CFGetTypeID asks an Objective-C object's _cfTypeID. Observed on macOS 27.0; Tests/main.m pins that it gives this number.
- (CFTypeID)_cfTypeID { return self.class.typeID; }

@end

@implementation AVCFXAsset

+ (CFTypeID)typeID {
    static CFTypeID type;
    return TypeNamed("AVCFURLAsset", &type);
}
- (instancetype)initWithURL:(NSURL *)url queue:(dispatch_queue_t)queue {
    if ((self = [super initWithQueue:queue])) _asset = [AVURLAsset URLAssetWithURL:url options:nil];
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<AVCFURLAsset %p>", self]; }

@end

@implementation AVCFXItem {
    AVCFXAsset *_from;
}

+ (CFTypeID)typeID {
    static CFTypeID type;
    return TypeNamed("AVCFPlayerItem", &type);
}
- (instancetype)initWithAsset:(AVCFXAsset *)asset queue:(dispatch_queue_t)queue {
    if ((self = [super initWithQueue:queue])) {
        _from = asset;
        _item = [AVPlayerItem playerItemWithAsset:asset.asset];
    }
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<AVCFPlayerItem %p>\n\t<URL: %@>\n\t<asset: [AVCFAsset %p]>", self, _from.asset.URL, _from]; }

@end

@implementation AVCFXPlayer {
    // The items that were given to the player, so that the same objects come back for those it plays.
    NSMutableArray<AVCFXItem *> *_given;
    os_unfair_lock _lock;
}

+ (CFTypeID)typeID {
    static CFTypeID type;
    return TypeNamed("AVCFPlayer", &type);
}
- (instancetype)initWithItems:(NSArray<AVCFXItem *> *)items queued:(BOOL)queued queue:(dispatch_queue_t)queue {
    if ((self = [super initWithQueue:queue])) {
        _lock = OS_UNFAIR_LOCK_INIT;
        _given = [NSMutableArray array];
        // An item plays in one place only, so one that comes twice counts once.
        for (AVCFXItem *item in items) {
            if (![_given containsObject:item]) [_given addObject:item];
        }
        NSArray<AVPlayerItem *> *inner = [_given valueForKey:@"item"];
        _player = queued ? [[AVQueuePlayer alloc] initWithItems:inner] : [AVPlayer playerWithPlayerItem:inner.firstObject];
    }
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<AVCFPlayer %p>", self]; }

/// The player's queue, or nil for a player of one item.
- (AVQueuePlayer *)queued { return [_player isKindOfClass:AVQueuePlayer.class] ? (AVQueuePlayer *)_player : nil; }

/// Runs a block with the items that the player still has, in the order they play.
- (id)withItems:(id (NS_NOESCAPE ^)(NSMutableArray<AVCFXItem *> *given, NSArray<AVCFXItem *> *playing))body {
    os_unfair_lock_lock(&_lock);
    NSArray<AVPlayerItem *> *inner = self.queued ? self.queued.items : _player.currentItem ? @[_player.currentItem] : @[];
    NSMutableArray<AVCFXItem *> *playing = [NSMutableArray array];
    for (AVPlayerItem *item in inner) {
        for (AVCFXItem *candidate in _given) {
            if (candidate.item == item) [playing addObject:candidate];
        }
    }
    [_given setArray:playing];
    id result = body(_given, playing);
    os_unfair_lock_unlock(&_lock);
    return result;
}

@end

static id Checked(const void *reference, Class kind) {
    id object = (__bridge id)reference;
    return [object isKindOfClass:kind] ? object : nil;
}
static AVCFXItem *ItemOf(AVCFPlayerItemRef item) { return Checked(item, AVCFXItem.class); }
static AVCFXPlayer *PlayerOf(AVCFPlayerRef player) { return Checked(player, AVCFXPlayer.class); }

// The status that the queue gives for an item that can't be put in or taken out. Seen with Apple's on macOS 27.0.
static const OSStatus NotInQueue = -12780;

#pragma mark Assets and items

AVCFURLAssetRef AVCFURLAssetCreateWithURLAndOptions(CFAllocatorRef allocator, CFURLRef url, CFDictionaryRef options, dispatch_queue_t queue) {
    if (!url || !queue) return NULL;
    return CFBridgingRetain([[AVCFXAsset alloc] initWithURL:(__bridge NSURL *)url queue:queue]);
}

CFTypeID AVCFPlayerItemGetTypeID(void) { return AVCFXItem.typeID; }

AVCFPlayerItemRef AVCFPlayerItemCreateWithAsset(CFAllocatorRef allocator, AVCFURLAssetRef asset, dispatch_queue_t queue) {
    AVCFXAsset *from = Checked(asset, AVCFXAsset.class);
    if (!from) return NULL;
    // QUIRK: an item without a queue tells on a queue of the system's. Seen in the description of Apple's item on macOS 27.0;
    // nothing here tells anything yet, so that no test pins it.
    return CFBridgingRetain([[AVCFXItem alloc] initWithAsset:from queue:queue ?: dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0)]);
}

CMTime AVCFPlayerItemGetCurrentTime(AVCFPlayerItemRef item) {
    CMTime time = ItemOf(item).item.currentTime;
    return CMTIME_IS_NUMERIC(time) ? time : kCMTimeZero;
}

CMTime AVCFPlayerItemGetDuration(AVCFPlayerItemRef item) {
    CMTime time = ItemOf(item).item.duration;
    return CMTIME_IS_NUMERIC(time) ? time : kCMTimeZero;
}

#pragma mark Players

CFTypeID AVCFPlayerGetTypeID(void) { return AVCFXPlayer.typeID; }
CFTypeID AVCFQueuePlayerGetTypeID(void) { return AVCFXPlayer.typeID; }

AVCFPlayerRef AVCFPlayerCreateWithPlayerItemAndOptions(CFAllocatorRef allocator, AVCFPlayerItemRef item, CFDictionaryRef options, dispatch_queue_t queue) {
    AVCFXItem *first = ItemOf(item);
    if (!first || !queue) return NULL;
    return CFBridgingRetain([[AVCFXPlayer alloc] initWithItems:@[first] queued:NO queue:queue]);
}

AVCFPlayerRef AVCFQueuePlayerCreateWithPlayerItemsAndOptions(CFAllocatorRef allocator, CFArrayRef items, CFDictionaryRef options, dispatch_queue_t queue) {
    NSMutableArray<AVCFXItem *> *list = [NSMutableArray array];
    for (id item in (__bridge NSArray *)items) {
        if ([item isKindOfClass:AVCFXItem.class]) [list addObject:item];
    }
    return CFBridgingRetain([[AVCFXPlayer alloc] initWithItems:list queued:YES queue:queue]);
}

AVCFPlayerItemRef AVCFPlayerCopyCurrentItem(AVCFPlayerRef player) {
    AVCFXPlayer *object = PlayerOf(player);
    AVPlayerItem *current = object.player.currentItem;
    return CFBridgingRetain([object withItems:^id(NSMutableArray<AVCFXItem *> *given, NSArray<AVCFXItem *> *playing) {
        for (AVCFXItem *item in playing) {
            if (item.item == current) return item;
        }
        return nil;
    }]);
}

CFIndex AVCFPlayerGetStatus(AVCFPlayerRef player) { return PlayerOf(player).player.status; }
float AVCFPlayerGetRate(AVCFPlayerRef player) { return PlayerOf(player).player.rate; }
void AVCFPlayerSetRate(AVCFPlayerRef player, float rate) { PlayerOf(player).player.rate = rate; }
float AVCFPlayerGetVolume(AVCFPlayerRef player) { return PlayerOf(player).player.volume; }
void AVCFPlayerSetVolume(AVCFPlayerRef player, float volume) { PlayerOf(player).player.volume = volume; }
Boolean AVCFPlayerIsMuted(AVCFPlayerRef player) { return PlayerOf(player).player.muted; }
void AVCFPlayerSetMuted(AVCFPlayerRef player, Boolean muted) { PlayerOf(player).player.muted = muted; }

#pragma mark Queues

CFArrayRef AVCFQueuePlayerCopyCurrentItems(AVCFPlayerRef player) {
    NSArray *items = [PlayerOf(player) withItems:^id(NSMutableArray<AVCFXItem *> *given, NSArray<AVCFXItem *> *playing) { return [playing copy]; }];
    return CFBridgingRetain(items ?: @[]);
}

void AVCFQueuePlayerAdvanceToNextItem(AVCFPlayerRef player) { [PlayerOf(player).queued advanceToNextItem]; }

/// Puts an item into a queue if it can be there, and says whether it can.
static BOOL Insert(AVCFPlayerRef player, AVCFPlayerItemRef item, AVCFPlayerItemRef afterItem, BOOL really) {
    AVCFXPlayer *object = PlayerOf(player);
    AVCFXItem *added = ItemOf(item), *after = ItemOf(afterItem);
    if (!object.queued || !added || (afterItem && !after)) return NO;
    return [[object withItems:^id(NSMutableArray<AVCFXItem *> *given, NSArray<AVCFXItem *> *playing) {
        if ([playing containsObject:added] || (after && ![playing containsObject:after])) return @NO;
        if (![object.queued canInsertItem:added.item afterItem:after.item]) return @NO;
        if (really) {
            [object.queued insertItem:added.item afterItem:after.item];
            [given addObject:added];
        }
        return @YES;
    }] boolValue];
}

Boolean AVCFQueuePlayerCanInsertItem(AVCFPlayerRef player, AVCFPlayerItemRef item, AVCFPlayerItemRef afterItem) { return Insert(player, item, afterItem, NO); }

OSStatus AVCFQueuePlayerInsertItem(AVCFPlayerRef player, AVCFPlayerItemRef item, AVCFPlayerItemRef afterItem) {
    return Insert(player, item, afterItem, YES) ? noErr : NotInQueue;
}

OSStatus AVCFQueuePlayerRemoveItem(AVCFPlayerRef player, AVCFPlayerItemRef item) {
    AVCFXPlayer *object = PlayerOf(player);
    AVCFXItem *removed = ItemOf(item);
    if (!object.queued || !removed) return NotInQueue;
    return [[object withItems:^id(NSMutableArray<AVCFXItem *> *given, NSArray<AVCFXItem *> *playing) {
        if (![playing containsObject:removed]) return @(NotInQueue);
        [object.queued removeItem:removed.item];
        return @(noErr);
    }] intValue];
}

void AVCFQueuePlayerRemoveAllItems(AVCFPlayerRef player) { [PlayerOf(player).queued removeAllItems]; }
