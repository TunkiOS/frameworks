#pragma once
#include <os/availability.h>
#import <Intents/INInteraction.h>

@class INParameter;

/// What a value was in a request.
@interface INInteraction()
/// The value in the request or the answer.
- (nullable id)parameterValueForParameter:(nonnull INParameter *)parameter API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
extern "C" {
#endif

/// Names a value in a request.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INParameter : NSObject <NSSecureCoding, NSCopying>
/// Names a value of a class.
+ (nonnull instancetype)parameterForClass:(nonnull Class)aClass keyPath:(nonnull NSString *)keyPath;
/// The parameter class.
@property (readonly, nonatomic) Class _Nonnull parameterClass;
/// The parameter key path.
@property (readonly, copy, nonatomic) NSString * _Nonnull parameterKeyPath;
/// Whether both name the same.
- (BOOL)isEqualToParameter:(nonnull INParameter *)parameter;
/// Says which one of several is meant.
- (void)setIndex:(NSUInteger)index forSubKeyPath:(nonnull NSString *)subKeyPath;
/// Which one of several is meant.
- (NSUInteger)indexForSubKeyPath:(nonnull NSString *)subKeyPath;
@end

#ifdef __cplusplus
}
#endif
