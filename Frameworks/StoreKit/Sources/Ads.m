#import "Bridge.h"

#if !TARGET_OS_OSX

// Ads. What an app says of them is checked, and reported to nobody.

@implementation SKAdImpression
@end

@implementation SKAdNetwork

static void Tell(void (^completion)(NSError *), NSInteger code) {
    if (!completion) return;
    NSError *error = code < 0 ? nil : [NSError errorWithDomain:SKANErrorDomain code:code userInfo:nil];
    dispatch_async(dispatch_get_main_queue(), ^{ completion(error); });
}

+ (void)startImpression:(SKAdImpression *)impression completionHandler:(void (^)(NSError *))completion { Tell(completion, SKChangeImpression(impression, YES)); }
+ (void)endImpression:(SKAdImpression *)impression completionHandler:(void (^)(NSError *))completion { Tell(completion, SKChangeImpression(impression, NO)); }

+ (void)registerAppForAdNetworkAttribution {}
+ (void)updateConversionValue:(NSInteger)conversionValue {}
+ (void)updatePostbackConversionValue:(NSInteger)conversionValue completionHandler:(void (^)(NSError *))completion {
    Tell(completion, SKCheckConversionValue(conversionValue));
}
+ (void)updatePostbackConversionValue:(NSInteger)fineValue coarseValue:(SKAdNetworkCoarseConversionValue)coarseValue completionHandler:(void (^)(NSError *))completion {
    [self updatePostbackConversionValue:fineValue completionHandler:completion];
}
+ (void)updatePostbackConversionValue:(NSInteger)fineValue coarseValue:(SKAdNetworkCoarseConversionValue)coarseValue lockWindow:(BOOL)lockWindow
                    completionHandler:(void (^)(NSError *))completion {
    [self updatePostbackConversionValue:fineValue completionHandler:completion];
}
@end

// Overlays, which are never shown.

@interface SKOverlayConfiguration ()
/// The header hides init.
- (instancetype)initPrivately;
@end
@implementation SKOverlayConfiguration
- (instancetype)initPrivately { return [super init]; }
@end

@implementation SKOverlayAppConfiguration {
    NSMutableDictionary<NSString *, id> *_values;
}
- (instancetype)initWithAppIdentifier:(NSString *)appIdentifier position:(SKOverlayPosition)position {
    if ((self = [super initPrivately])) {
        _appIdentifier = appIdentifier;
        _position = position;
        _userDismissible = YES;
        _values = [NSMutableDictionary dictionary];
    }
    return self;
}
- (void)setAdditionalValue:(id)value forKey:(NSString *)key { _values[key] = value; }
- (id)additionalValueForKey:(NSString *)key { return _values[key]; }
- (void)setAdImpression:(SKAdImpression *)impression {}
@end

@implementation SKOverlayAppClipConfiguration {
    NSMutableDictionary<NSString *, id> *_values;
}
- (instancetype)initWithPosition:(SKOverlayPosition)position {
    if ((self = [super initPrivately])) {
        _position = position;
        _values = [NSMutableDictionary dictionary];
    }
    return self;
}
- (void)setAdditionalValue:(id)value forKey:(NSString *)key { _values[key] = value; }
- (id)additionalValueForKey:(NSString *)key { return _values[key]; }
@end

/// Only an overlay that is shown has one.
@implementation SKOverlayTransitionContext
- (void)addAnimationBlock:(void (^)(void))block {}
@end

@implementation SKOverlay
- (instancetype)initWithConfiguration:(SKOverlayConfiguration *)configuration {
    if ((self = [super init])) _configuration = configuration;
    return self;
}
- (void)presentInScene:(UIWindowScene *)scene {
    dispatch_async(dispatch_get_main_queue(), ^{
        id<SKOverlayDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:@selector(storeOverlay:didFailToLoadWithError:)]) [delegate storeOverlay:self didFailToLoadWithError:SKStoreError(SKErrorUnsupportedPlatform)];
    });
}
+ (void)dismissOverlayInScene:(UIWindowScene *)scene {}
@end
#endif
