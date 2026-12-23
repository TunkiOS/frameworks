#import "Bridge.h"

/// The cameras attached, by their keys, which all browsers share. These, and the browsers, are the main queue's.
static NSMutableDictionary<NSString *, ICDevice *> *attached;
static NSMutableArray<ICDeviceBrowser *> *browsers;
/// Whether the cameras that are there have been looked for since the first browser started.
static BOOL hasLooked;

@interface ICDeviceBrowser ()
- (void)announceAdded:(NSArray<ICDevice *> *)added removed:(NSArray<ICDevice *> *)removed;
- (void)announceAll;
@end

static void Changed(NSArray<NSDictionary *> *added, NSArray<NSString *> *removed) {
    NSMutableArray *came = [NSMutableArray array], *went = [NSMutableArray array];
    if (!attached) attached = [NSMutableDictionary dictionary];
    for (NSString *key in removed) {
        ICDevice *device = attached[key];
        if (device) [went addObject:device];
        attached[key] = nil;
    }
    for (NSDictionary *camera in added) {
        ICDevice *device = [[ICCameraDevice alloc] initWithCamera:camera];
        attached[camera[@"key"]] = device;
        [came addObject:device];
    }
    BOOL isFirst = !hasLooked;
    hasLooked = YES;
    for (ICDeviceBrowser *browser in [browsers copy]) {
        if (isFirst) [browser announceAll];
        else [browser announceAdded:came removed:went];
    }
    for (ICDevice *device in went) [device wasRemoved];
}

static void OnMain(void (^body)(void)) {
    if (NSThread.isMainThread) body();
    else dispatch_async(dispatch_get_main_queue(), body);
}

@implementation ICDeviceBrowser {
    __unsafe_unretained id<ICDeviceBrowserDelegate> _delegate;
    ICDeviceTypeMask _mask;
    BOOL _isBrowsing;
    NSMutableArray<ICDevice *> *_devices;
#if !TARGET_OS_OSX
    ICAuthorizationStatus _contents, _control;
#endif
}

- (nonnull instancetype)init {
    if ((self = [super init])) {
        _mask = (ICDeviceTypeMask)(ICDeviceTypeMaskCamera | ICDeviceLocationTypeMaskLocal);
        _devices = [NSMutableArray array];
    }
    return self;
}

- (id<ICDeviceBrowserDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<ICDeviceBrowserDelegate>)value { _delegate = value; }
- (BOOL)isBrowsing { @synchronized(self) { return _isBrowsing; } }
- (ICDeviceTypeMask)browsedDeviceTypeMask { return _mask; }
- (void)setBrowsedDeviceTypeMask:(ICDeviceTypeMask)value { _mask = value; }
- (NSArray<ICDevice *> *)devices { @synchronized(self) { return [_devices copy]; } }
- (ICDevice *)preferredDevice { return nil; }

#if !TARGET_OS_OSX
#pragma mark Permission

// The cameras here are volumes, which the system lets a program read or not by itself. So there is no question for the user, and the
// answer to one is yes.
- (ICAuthorizationStatus)contentsAuthorizationStatus { @synchronized(self) { return _contents ?: ICAuthorizationStatusNotDetermined; } }
- (ICAuthorizationStatus)controlAuthorizationStatus { @synchronized(self) { return _control ?: ICAuthorizationStatusNotDetermined; } }
- (void)requestContentsAuthorizationWithCompletion:(void (^)(ICAuthorizationStatus))completion {
    @synchronized(self) { _contents = ICAuthorizationStatusAuthorized; }
    dispatch_async(dispatch_get_main_queue(), ^{ completion(self.contentsAuthorizationStatus); });
}
- (void)requestControlAuthorizationWithCompletion:(void (^)(ICAuthorizationStatus))completion {
    @synchronized(self) { _control = ICAuthorizationStatusAuthorized; }
    dispatch_async(dispatch_get_main_queue(), ^{ completion(self.controlAuthorizationStatus); });
}
- (void)resetContentsAuthorizationWithCompletion:(void (^)(ICAuthorizationStatus))completion {
    @synchronized(self) { _contents = nil; }
    dispatch_async(dispatch_get_main_queue(), ^{ completion(self.contentsAuthorizationStatus); });
}
- (void)resetControlAuthorizationWithCompletion:(void (^)(ICAuthorizationStatus))completion {
    @synchronized(self) { _control = nil; }
    dispatch_async(dispatch_get_main_queue(), ^{ completion(self.controlAuthorizationStatus); });
}
#endif

- (void)start {
    // As documented, there is no search without a delegate to tell.
    if (!_delegate) return;
    @synchronized(self) {
        if (_isBrowsing) return;
        _isBrowsing = YES;
    }
    OnMain(^{
        if (!browsers) browsers = [NSMutableArray array];
        [browsers addObject:self];
        if (browsers.count == 1) {
            hasLooked = NO;
            ICWatchCameras(^(NSArray *added, NSArray *removed) { Changed(added, removed); });
        } else if (hasLooked) {
            dispatch_async(dispatch_get_main_queue(), ^{ [self announceAll]; });
        }
    });
}

- (void)stop {
    @synchronized(self) {
        if (!_isBrowsing) return;
        _isBrowsing = NO;
    }
    OnMain(^{
        [browsers removeObjectIdenticalTo:self];
        if (browsers && !browsers.count) ICStopWatchingCameras();
    });
}

/// Tells of all the cameras there are, and that these are all.
- (void)announceAll {
    if (!self.isBrowsing) return;
    NSMutableArray *gone = [NSMutableArray array];
    for (ICDevice *device in self.devices) {
        if (![attached.allValues containsObject:device]) [gone addObject:device];
    }
    [self announceAdded:attached.allValues ?: @[] removed:gone];
#if TARGET_OS_OSX
    if ([_delegate respondsToSelector:@selector(deviceBrowserDidEnumerateLocalDevices:)]) [_delegate deviceBrowserDidEnumerateLocalDevices:self];
#endif
}

- (void)announceAdded:(NSArray<ICDevice *> *)added removed:(NSArray<ICDevice *> *)removed {
    NSUInteger wanted = ICDeviceTypeMaskCamera | ICDeviceLocationTypeMaskLocal;
    NSMutableArray *came = [NSMutableArray array], *went = [NSMutableArray array];
    @synchronized(self) {
        for (ICDevice *device in added) {
            if ((_mask & wanted) == wanted && ![_devices containsObject:device]) [came addObject:device];
        }
        for (ICDevice *device in removed) {
            if ([_devices containsObject:device]) [went addObject:device];
        }
        [_devices addObjectsFromArray:came];
        [_devices removeObjectsInArray:went];
    }
    // The delegate may stop the search, after which it hears nothing more.
    for (NSUInteger i = 0; i < came.count && self.isBrowsing; i++) [_delegate deviceBrowser:self didAddDevice:came[i] moreComing:i + 1 < came.count];
    for (NSUInteger i = 0; i < went.count && self.isBrowsing; i++) [_delegate deviceBrowser:self didRemoveDevice:went[i] moreGoing:i + 1 < went.count];
}
@end
