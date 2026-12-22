#pragma once
#include <os/availability.h>
#import <PHASE/PHASEEnvelope.h>
#import <PHASE/PHASETypes.h>
#import <PHASE/PHASEDefinition.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMetaParameterDefinition : PHASEDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) id _Nonnull value;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASENumberMetaParameterDefinition : PHASEMetaParameterDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(double)value identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithValue:(double)value;
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) double minimum;
@property (readonly, nonatomic) double maximum;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEStringMetaParameterDefinition : PHASEMetaParameterDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(nonnull NSString *)value identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithValue:(nonnull NSString *)value __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMappedMetaParameterDefinition : PHASENumberMetaParameterDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(double)value identifier:(nonnull NSString *)identifier __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(double)value __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum identifier:(nonnull NSString *)identifier __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum __attribute__((unavailable));
- (nonnull instancetype)initWithInputMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)inputMetaParameterDefinition envelope:(nonnull PHASEEnvelope *)envelope identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithInputMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)inputMetaParameterDefinition envelope:(nonnull PHASEEnvelope *)envelope __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) PHASEEnvelope * _Nonnull envelope;
@property (readonly, nonatomic, strong) PHASENumberMetaParameterDefinition * _Nonnull inputMetaParameterDefinition;
@property (readonly, nonatomic) double minimum __attribute__((unavailable)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) double maximum __attribute__((unavailable)) API_AVAILABLE(ios(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMetaParameter : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSString * _Nonnull identifier;
@property (readwrite, nonatomic, strong) id _Nonnull value;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASENumberMetaParameter : PHASEMetaParameter
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) double minimum;
@property (readonly, nonatomic) double maximum;
- (void)fadeToValue:(double)value duration:(NSTimeInterval)duration __attribute__((swift_name("fade(value:duration:)")));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEStringMetaParameter : PHASEMetaParameter
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
