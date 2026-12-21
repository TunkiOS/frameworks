#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSSharingService (AppKitLookupEntries)
+ (nullable NSSharingService *)_appKitSharingServiceNamed:(NSString *)name;
+ (NSArray<NSSharingService *> *)_appKitSharingServicesForItems:(NSArray *)items;
@end

@implementation NSSharingService (NSSharingServiceLookup)

+ (NSArray<NSSharingService *> *)sharingServicesForItems:(NSArray *)items {
    return [self _appKitSharingServicesForItems:items];
}

+ (nullable NSSharingService *)sharingServiceNamed:(NSSharingServiceName)serviceName {
    return [self _appKitSharingServiceNamed:serviceName];
}

@end

NS_ASSUME_NONNULL_END
#endif
