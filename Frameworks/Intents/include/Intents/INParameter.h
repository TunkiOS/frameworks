#pragma once
#include <os/availability.h>
#import <Intents/INInteraction.h>

@class INParameter;

@interface INInteraction()
- (nullable id)parameterValueForParameter:(nonnull INParameter *)parameter API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INParameter : NSObject <NSSecureCoding, NSCopying>
+ (nonnull instancetype)parameterForClass:(nonnull Class)aClass keyPath:(nonnull NSString *)keyPath;
@property (readonly, nonatomic) Class _Nonnull parameterClass;
@property (readonly, copy, nonatomic) NSString * _Nonnull parameterKeyPath;
- (BOOL)isEqualToParameter:(nonnull INParameter *)parameter;
- (void)setIndex:(NSUInteger)index forSubKeyPath:(nonnull NSString *)subKeyPath;
- (NSUInteger)indexForSubKeyPath:(nonnull NSString *)subKeyPath;
@end

#ifdef __cplusplus
}
#endif
