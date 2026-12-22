#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>

@class SBAppContext;
@class SBElementArray<ObjectType>;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.5), macCatalyst(13.0))
@interface SBObject : NSObject <NSCoding> {
@protected
    AEDesc _specifier;
    SBAppContext *_ctx;
    id _reserved;
}
- (nonnull instancetype)init;
- (nonnull instancetype)initWithProperties:(nonnull NSDictionary *)properties;
- (nonnull instancetype)initWithData:(nonnull id)data;
- (nullable id)get;
- (nullable NSError *)lastError API_AVAILABLE(macos(10.6));
@end

API_AVAILABLE(macCatalyst(13.0), macos(10.5))
@interface SBObject(SBGlueInterface)
- (nonnull instancetype)initWithElementCode:(DescType)code properties:(nullable NSDictionary<NSString *,id> *)properties data:(nullable id)data;
- (nonnull SBObject *)propertyWithCode:(AEKeyword)code;
- (nonnull SBObject *)propertyWithClass:(nonnull Class)cls code:(AEKeyword)code;
- (nonnull SBElementArray *)elementArrayWithCode:(DescType)code;
- (nonnull id)sendEvent:(AEEventClass)eventClass id:(AEEventID)eventID parameters:(DescType)firstParamCode, ...;
- (void)setTo:(nullable id)value;
@end

#ifdef __cplusplus
}
#endif
