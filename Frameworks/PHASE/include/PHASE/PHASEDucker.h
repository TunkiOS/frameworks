#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>
#import <PHASE/PHASEGroup.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEDucker : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine sourceGroups:(nonnull NSSet<PHASEGroup *> *)sourceGroups targetGroups:(nonnull NSSet<PHASEGroup *> *)targetGroups gain:(double)gain attackTime:(double)attackTime releaseTime:(double)releaseTime attackCurve:(PHASECurveType)attackCurve releaseCurve:(PHASECurveType)releaseCurve __attribute__((swift_name("init(engine:sourceGroups:targetGroups:gain:attackTime:releaseTime:attackCurve:releaseCurve:)")));
- (void)activate;
- (void)deactivate;
@property (readonly, copy, nonatomic) NSSet<PHASEGroup *> * _Nonnull sourceGroups;
@property (readonly, copy, nonatomic) NSSet<PHASEGroup *> * _Nonnull targetGroups;
@property (readonly, getter=isActive) BOOL active;
@property (readonly, nonatomic) double gain;
@property (readonly, nonatomic) double attackTime;
@property (readonly, nonatomic) double releaseTime;
@property (readonly, nonatomic) PHASECurveType attackCurve;
@property (readonly, nonatomic) PHASECurveType releaseCurve;
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
