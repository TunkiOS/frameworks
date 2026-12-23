// Scenes shown on hardware attached to the device. It is written in
// Objective-C because the SDK makes these classes unavailable on Mac
// Catalyst, where Swift cannot implement them. No accessory is ever
// attached here: a registration reports that its hardware is missing, and
// connection options carry no accessory values.

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface UISceneAccessory ()
@property (nonatomic, copy) NSString *kind;
@property (nonatomic, strong) UISceneConfiguration *configuration;
@property (nonatomic, strong, nullable) id userInfo;
- (instancetype)initWithKind:(NSString *)kind;
@end

@implementation UISceneAccessory

- (instancetype)initWithKind:(NSString *)kind {
    if ((self = [super init])) _kind = [kind copy];
    return self;
}

+ (instancetype)accessoryOfKind:(NSString *)kind configuration:(UISceneConfiguration *)configuration userInfo:(id)userInfo {
    UISceneAccessory *made = [[self alloc] initWithKind:kind];
    made.configuration = configuration;
    made.userInfo = userInfo;
    return made;
}

+ (instancetype)externalNonInteractiveSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration {
    return [self accessoryOfKind:@"externalNonInteractive" configuration:sceneConfiguration userInfo:nil];
}

+ (instancetype)externalNonInteractiveSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration userInfo:(id)userInfo {
    return [self accessoryOfKind:@"externalNonInteractive" configuration:sceneConfiguration userInfo:userInfo];
}

+ (instancetype)cameraCaptureSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration {
    return [self accessoryOfKind:@"cameraCapture" configuration:sceneConfiguration userInfo:nil];
}

+ (instancetype)cameraCaptureSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration userInfo:(id)userInfo {
    return [self accessoryOfKind:@"cameraCapture" configuration:sceneConfiguration userInfo:userInfo];
}

@end

@implementation UISceneAccessoryRegistration
@synthesize enabled = _enabled;

// Made only by a view controller's registerSceneAccessory:, as the public init is unavailable.
- (instancetype)initForAccessory {
    return [super init];
}

// No accessory hardware is attached here.
- (BOOL)isAvailable {
    return NO;
}

@end

@implementation UISceneConnectionOptions (UISceneAccessory)

// Scenes here are never made for an accessory.
- (id)sceneAccessoryUserInfo {
    return nil;
}

@end
