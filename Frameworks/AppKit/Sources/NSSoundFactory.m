#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSSound (AppKitFactoryEntry)
+ (nullable NSSound *)_appKitSoundNamed:(NSString *)name;
@end

@implementation NSSound (NSSoundFactory)

+ (nullable NSSound *)soundNamed:(NSSoundName)name {
    return [self _appKitSoundNamed:name];
}

@end

NS_ASSUME_NONNULL_END
#endif
