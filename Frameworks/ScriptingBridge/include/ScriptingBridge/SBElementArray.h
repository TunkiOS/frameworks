#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ScriptingBridge/SBObject.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.5), macCatalyst(13.0))
@interface SBElementArray<ObjectType> : NSMutableArray<ObjectType> {
@protected
    SBObject *_parent;
    DescType _elementCode;
    void *_reserved;
}
- (nonnull ObjectType)objectWithName:(nonnull NSString *)name;
- (nonnull ObjectType)objectWithID:(nonnull id)identifier;
- (nonnull ObjectType)objectAtLocation:(nonnull id)location;
- (nonnull NSArray<id> *)arrayByApplyingSelector:(nonnull SEL)selector;
- (nonnull NSArray<id> *)arrayByApplyingSelector:(nonnull SEL)aSelector withObject:(nonnull id)argument;
- (nullable NSArray<ObjectType> *)get;
@end

#ifdef __cplusplus
}
#endif
