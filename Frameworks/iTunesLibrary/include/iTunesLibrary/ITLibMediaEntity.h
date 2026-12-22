#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibMediaEntity : NSObject {
@protected
    NSMutableDictionary *_fields;
    NSNumber *_persistentID;
}
@property (readonly, retain, nonatomic) NSNumber * _Nonnull persistentID;
- (nullable id)valueForProperty:(nonnull NSString *)property;
- (void)enumerateValuesForProperties:(NSSet<NSString *> * _Nullable)properties usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, id _Nonnull __strong, BOOL * _Nonnull))block;
- (void)enumerateValuesExceptForProperties:(NSSet<NSString *> * _Nullable)properties usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, id _Nonnull __strong, BOOL * _Nonnull))block;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull ITLibMediaEntityPropertyPersistentID;

#ifdef __cplusplus
}
#endif
