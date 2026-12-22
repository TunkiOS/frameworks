#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKIdentityElement;
@class PKIdentityIntentToStore;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol PKIdentityDocumentDescriptor <NSObject>
@property (readonly, nonatomic) NSArray<PKIdentityElement *> * _Nonnull elements;
@property (copy, nonatomic) NSArray<NSData *> * _Nonnull issuerIdentifiers API_AVAILABLE(ios(27.0), visionos(27.0));
- (nullable PKIdentityIntentToStore *)intentToStoreForElement:(nonnull PKIdentityElement *)element __attribute__((swift_name("intentToStore(element:)")));
- (void)addElements:(nonnull NSArray<PKIdentityElement *> *)elements withIntentToStore:(nonnull PKIdentityIntentToStore *)intentToStore __attribute__((swift_name("addElements(_:intentToStore:)")));
@end

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityDriversLicenseDescriptor : NSObject <PKIdentityDocumentDescriptor>
@end

API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityNationalIDCardDescriptor : NSObject <PKIdentityDocumentDescriptor>
@property (copy, nonatomic, nullable) NSString *regionCode __attribute__((swift_private));
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityPhotoIDDescriptor : NSObject <PKIdentityDocumentDescriptor>
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityAnyOfDescriptor : NSObject <PKIdentityDocumentDescriptor>
@property (readonly, nonatomic) NSArray<id<PKIdentityDocumentDescriptor>> * _Nonnull descriptors;
- (nonnull instancetype)initWithDescriptors:(nonnull NSArray<id<PKIdentityDocumentDescriptor>> *)descriptors __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
