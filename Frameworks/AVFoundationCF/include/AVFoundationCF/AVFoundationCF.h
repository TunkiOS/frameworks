// Written for this project: Apple publishes no header for this framework. The names are in the SDK's list of exports, and the
// types are those that calls with chosen arguments agree with on macOS 27.0.
#import <CoreFoundation/CoreFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import <dispatch/dispatch.h>

CF_ASSUME_NONNULL_BEGIN
CF_EXTERN_C_BEGIN

/// A piece of media at a URL. A Core Foundation object.
typedef const struct CF_BRIDGED_TYPE(id) OpaqueAVCFURLAsset *AVCFURLAssetRef;
/// One playing of an asset, with its own position in time. A Core Foundation object.
typedef const struct CF_BRIDGED_TYPE(id) OpaqueAVCFPlayerItem *AVCFPlayerItemRef;
/// What plays items: one item, or a queue of them one after the other. A Core Foundation object.
typedef const struct CF_BRIDGED_TYPE(id) OpaqueAVCFPlayer *AVCFPlayerRef;

#define AVCF_EXPORT __attribute__((visibility("default"))) extern

/// The asset at a URL. `queue` is where the asset tells of what happens to it, and without a URL or a queue there is no asset.
/// The options aren't looked at here.
AVCF_EXPORT AVCFURLAssetRef _Nullable AVCFURLAssetCreateWithURLAndOptions(CFAllocatorRef _Nullable allocator, CFURLRef _Nullable url, CFDictionaryRef _Nullable options,
                                                                          dispatch_queue_t _Nullable queue) CF_RETURNS_RETAINED;

/// The Core Foundation type of player items.
AVCF_EXPORT CFTypeID AVCFPlayerItemGetTypeID(void);
/// An item that plays an asset. NULL without an asset; the queue may be NULL.
AVCF_EXPORT AVCFPlayerItemRef _Nullable AVCFPlayerItemCreateWithAsset(CFAllocatorRef _Nullable allocator, AVCFURLAssetRef _Nullable asset,
                                                                      dispatch_queue_t _Nullable queue) CF_RETURNS_RETAINED;
/// Where in its media the item is. Zero before it has played.
AVCF_EXPORT CMTime AVCFPlayerItemGetCurrentTime(AVCFPlayerItemRef item);
/// How long the item's media is. Zero as long as that isn't known.
AVCF_EXPORT CMTime AVCFPlayerItemGetDuration(AVCFPlayerItemRef item);

/// The Core Foundation type of players, which is that of queue players too.
AVCF_EXPORT CFTypeID AVCFPlayerGetTypeID(void);
/// A player for one item. NULL without an item or a queue. The options aren't looked at here.
AVCF_EXPORT AVCFPlayerRef _Nullable AVCFPlayerCreateWithPlayerItemAndOptions(CFAllocatorRef _Nullable allocator, AVCFPlayerItemRef _Nullable item,
                                                                             CFDictionaryRef _Nullable options, dispatch_queue_t _Nullable queue) CF_RETURNS_RETAINED;
/// The item that the player plays now, or NULL.
AVCF_EXPORT AVCFPlayerItemRef _Nullable AVCFPlayerCopyCurrentItem(AVCFPlayerRef player) CF_RETURNS_RETAINED;
/// Whether the player can play: 0 as long as that isn't known, 1 when it can, 2 when it failed.
AVCF_EXPORT CFIndex AVCFPlayerGetStatus(AVCFPlayerRef player);
/// How fast the player plays: 0 when it is paused, 1 at the media's own speed.
AVCF_EXPORT float AVCFPlayerGetRate(AVCFPlayerRef player);
/// Plays at a speed, or pauses with 0.
AVCF_EXPORT void AVCFPlayerSetRate(AVCFPlayerRef player, float rate);
/// How loud the player is, from 0 to 1. A new player has 1.
AVCF_EXPORT float AVCFPlayerGetVolume(AVCFPlayerRef player);
/// Sets how loud the player is. The value is kept as given.
AVCF_EXPORT void AVCFPlayerSetVolume(AVCFPlayerRef player, float volume);
/// Whether the player's sound is off.
AVCF_EXPORT Boolean AVCFPlayerIsMuted(AVCFPlayerRef player);
/// Turns the player's sound off or on, which leaves its volume alone.
AVCF_EXPORT void AVCFPlayerSetMuted(AVCFPlayerRef player, Boolean muted);

/// The same as `AVCFPlayerGetTypeID`.
AVCF_EXPORT CFTypeID AVCFQueuePlayerGetTypeID(void);
/// A player for a list of items, which may be NULL or empty. The options aren't looked at here.
AVCF_EXPORT AVCFPlayerRef _Nullable AVCFQueuePlayerCreateWithPlayerItemsAndOptions(CFAllocatorRef _Nullable allocator, CFArrayRef _Nullable items,
                                                                                   CFDictionaryRef _Nullable options, dispatch_queue_t _Nullable queue) CF_RETURNS_RETAINED;
/// The items that are played now and later, in order.
AVCF_EXPORT CFArrayRef AVCFQueuePlayerCopyCurrentItems(AVCFPlayerRef player) CF_RETURNS_RETAINED;
/// Ends the current item and goes on with the next one.
AVCF_EXPORT void AVCFQueuePlayerAdvanceToNextItem(AVCFPlayerRef player);
/// Whether an item can be put after another, or at the end for NULL: not if it is in the queue already, and not after one that isn't.
AVCF_EXPORT Boolean AVCFQueuePlayerCanInsertItem(AVCFPlayerRef player, AVCFPlayerItemRef _Nullable item, AVCFPlayerItemRef _Nullable afterItem);
/// Puts an item after another, or at the end for NULL. It gives 0, or -12780 where the item can't be put.
AVCF_EXPORT OSStatus AVCFQueuePlayerInsertItem(AVCFPlayerRef player, AVCFPlayerItemRef _Nullable item, AVCFPlayerItemRef _Nullable afterItem);
/// Takes an item out. It gives 0, or -12780 if the item isn't in the queue.
AVCF_EXPORT OSStatus AVCFQueuePlayerRemoveItem(AVCFPlayerRef player, AVCFPlayerItemRef _Nullable item);
/// Takes all items out.
AVCF_EXPORT void AVCFQueuePlayerRemoveAllItems(AVCFPlayerRef player);

CF_EXTERN_C_END
CF_ASSUME_NONNULL_END
