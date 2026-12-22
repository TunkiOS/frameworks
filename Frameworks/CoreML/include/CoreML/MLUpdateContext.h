#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>

@class MLUpdateTask;
@class MLMetricKey;
@protocol MLWritable;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), tvos(14.0))
@interface MLUpdateContext : NSObject
@property (readonly, nonatomic) MLUpdateTask * _Nonnull task;
@property (readonly, nonatomic) MLModel<MLWritable> * _Nonnull model;
@property (readonly, nonatomic) MLUpdateProgressEvent event;
@property (readonly, nonatomic) NSDictionary<MLMetricKey *,id> * _Nonnull metrics;
@property (readonly, nonatomic) NSDictionary<MLParameterKey *,id> * _Nonnull parameters;
@end

#ifdef __cplusplus
}
#endif
