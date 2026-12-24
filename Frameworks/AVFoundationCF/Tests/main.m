// The functions of AVFoundationCF, called through this project's header. Nothing is played, so that nothing is heard. Every check holds for
// Apple's AVFoundationCF on macOS 27.0 too.
#import <AVFoundationCF/AVFoundationCF.h>
#import <Foundation/Foundation.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

static NSArray *itemsOf(AVCFPlayerRef player) { return CFBridgingRelease(AVCFQueuePlayerCopyCurrentItems(player)); }
static id currentOf(AVCFPlayerRef player) { return CFBridgingRelease(AVCFPlayerCopyCurrentItem(player)); }

int main(void) {
    @autoreleasepool {
        CFURLRef url = (__bridge CFURLRef)[NSURL fileURLWithPath:@"/nonexistent/movie.mov"];
        dispatch_queue_t queue = dispatch_get_main_queue();

        // Assets: a URL and a queue are needed.
        AVCFURLAssetRef asset = AVCFURLAssetCreateWithURLAndOptions(NULL, url, NULL, queue);
        CHECK(asset != NULL && CFGetRetainCount(asset) == 1);
        CHECK(AVCFURLAssetCreateWithURLAndOptions(NULL, NULL, NULL, queue) == NULL);
        CHECK(AVCFURLAssetCreateWithURLAndOptions(NULL, url, NULL, NULL) == NULL);
        CHECK([CFBridgingRelease(CFCopyDescription(asset)) hasPrefix:@"<AVCFURLAsset 0x"]);

        // Items: an asset is needed, a queue isn't. A new item is at zero, and so is its duration as long as the media isn't known.
        AVCFPlayerItemRef item = AVCFPlayerItemCreateWithAsset(NULL, asset, queue);
        CHECK(item != NULL && CFGetTypeID(item) == AVCFPlayerItemGetTypeID());
        CHECK(AVCFPlayerItemCreateWithAsset(NULL, NULL, queue) == NULL);
        AVCFPlayerItemRef unqueued = AVCFPlayerItemCreateWithAsset(NULL, asset, NULL);
        CHECK(unqueued != NULL && unqueued != item);
        CMTime time = AVCFPlayerItemGetCurrentTime(item), duration = AVCFPlayerItemGetDuration(item);
        CHECK(time.value == 0 && time.timescale == 1 && time.flags == kCMTimeFlags_Valid);
        CHECK(duration.value == 0 && duration.timescale == 1 && duration.flags == kCMTimeFlags_Valid);
        CHECK([CFBridgingRelease(CFCopyDescription(item)) hasPrefix:@"<AVCFPlayerItem 0x"]);
        CHECK([CFBridgingRelease(CFCopyDescription(item)) containsString:@"<URL: file:///nonexistent/movie.mov>"]);

        // Players: an item and a queue are needed.
        AVCFPlayerRef player = AVCFPlayerCreateWithPlayerItemAndOptions(NULL, item, NULL, queue);
        CHECK(player != NULL && CFGetTypeID(player) == AVCFPlayerGetTypeID() && AVCFPlayerGetTypeID() == AVCFQueuePlayerGetTypeID());
        CHECK(AVCFPlayerGetTypeID() != AVCFPlayerItemGetTypeID() && AVCFPlayerGetTypeID() != CFStringGetTypeID());
        CHECK(AVCFPlayerCreateWithPlayerItemAndOptions(NULL, NULL, NULL, queue) == NULL);
        CHECK(AVCFPlayerCreateWithPlayerItemAndOptions(NULL, unqueued, NULL, NULL) == NULL);
        CHECK(AVCFPlayerGetStatus(player) == 0 && AVCFPlayerGetRate(player) == 0 && AVCFPlayerGetVolume(player) == 1 && !AVCFPlayerIsMuted(player));
        CHECK(currentOf(player) == (__bridge id)item);
        AVCFPlayerSetVolume(player, 0.25f);
        AVCFPlayerSetMuted(player, true);
        CHECK(AVCFPlayerGetVolume(player) == 0.25f && AVCFPlayerIsMuted(player));
        AVCFPlayerSetMuted(player, false);
        CHECK(AVCFPlayerGetVolume(player) == 0.25f && !AVCFPlayerIsMuted(player));
        AVCFPlayerSetRate(player, 0);
        CHECK(AVCFPlayerGetRate(player) == 0);
        CHECK([CFBridgingRelease(CFCopyDescription(player)) hasPrefix:@"<AVCFPlayer 0x"]);
        // A retain and a release, as for every Core Foundation object.
        CFIndex count = CFGetRetainCount(player);
        CFRetain(player);
        CHECK(CFGetRetainCount(player) == count + 1);
        CFRelease(player);
        CHECK(CFGetRetainCount(player) == count);

        // Queues.
        AVCFPlayerItemRef first = AVCFPlayerItemCreateWithAsset(NULL, asset, queue), second = AVCFPlayerItemCreateWithAsset(NULL, asset, queue),
                          third = AVCFPlayerItemCreateWithAsset(NULL, asset, queue);
        AVCFPlayerRef list = AVCFQueuePlayerCreateWithPlayerItemsAndOptions(NULL, (__bridge CFArrayRef)@[(__bridge id)first, (__bridge id)second], NULL, queue);
        CHECK(list != NULL && CFGetTypeID(list) == AVCFQueuePlayerGetTypeID());
        CHECK(([itemsOf(list) isEqual:@[(__bridge id)first, (__bridge id)second]]) && currentOf(list) == (__bridge id)first);
        CHECK(AVCFQueuePlayerCanInsertItem(list, third, NULL) && AVCFQueuePlayerCanInsertItem(list, third, first));
        CHECK(!AVCFQueuePlayerCanInsertItem(list, first, NULL) && !AVCFQueuePlayerCanInsertItem(list, third, third) && !AVCFQueuePlayerCanInsertItem(list, NULL, NULL));
        CHECK(AVCFQueuePlayerInsertItem(list, first, NULL) == -12780 && itemsOf(list).count == 2);
        CHECK(AVCFQueuePlayerInsertItem(list, third, first) == 0);
        CHECK(([itemsOf(list) isEqual:@[(__bridge id)first, (__bridge id)third, (__bridge id)second]]));
        AVCFQueuePlayerAdvanceToNextItem(list);
        CHECK(([itemsOf(list) isEqual:@[(__bridge id)third, (__bridge id)second]]) && currentOf(list) == (__bridge id)third);
        CHECK(AVCFQueuePlayerRemoveItem(list, first) == -12780 && AVCFQueuePlayerRemoveItem(list, second) == 0);
        CHECK(([itemsOf(list) isEqual:@[(__bridge id)third]]));
        // An item that left the queue can come back.
        CHECK(AVCFQueuePlayerCanInsertItem(list, second, NULL) && AVCFQueuePlayerInsertItem(list, second, NULL) == 0 && itemsOf(list).count == 2);
        AVCFQueuePlayerRemoveAllItems(list);
        CHECK(itemsOf(list).count == 0 && currentOf(list) == nil);
        AVCFQueuePlayerAdvanceToNextItem(list);
        CHECK(itemsOf(list).count == 0);

        // A queue with no items, given as NULL or as an empty list.
        AVCFPlayerRef none = AVCFQueuePlayerCreateWithPlayerItemsAndOptions(NULL, NULL, NULL, queue);
        AVCFPlayerRef empty = AVCFQueuePlayerCreateWithPlayerItemsAndOptions(NULL, (__bridge CFArrayRef)@[], NULL, queue);
        CHECK(none != NULL && empty != NULL && itemsOf(none).count == 0 && itemsOf(empty).count == 0 && currentOf(empty) == nil);
        CHECK(AVCFPlayerGetVolume(empty) == 1 && AVCFPlayerGetRate(empty) == 0);

        for (id object in @[(__bridge id)none, (__bridge id)empty, (__bridge id)list, (__bridge id)first, (__bridge id)second, (__bridge id)third, (__bridge id)player,
                            (__bridge id)unqueued, (__bridge id)item, (__bridge id)asset])
            CFRelease((__bridge CFTypeRef)object);
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
