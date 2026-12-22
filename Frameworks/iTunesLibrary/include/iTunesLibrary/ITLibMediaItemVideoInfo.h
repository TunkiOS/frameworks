#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibMediaItemVideoInfo : NSObject {
@protected
    NSString *_series;
    NSString *_sortSeries;
    NSUInteger _season;
    NSString *_episode;
    NSInteger _episodeOrder;
    BOOL _hd;
    NSUInteger _videoWidth;
    NSUInteger _videoHeight;
}
@property (readonly, copy, nonatomic, nullable) NSString *series;
@property (readonly, copy, nonatomic, nullable) NSString *sortSeries;
@property (readonly, assign, nonatomic) NSUInteger season;
@property (readonly, copy, nonatomic, nullable) NSString *episode;
@property (readonly, assign, nonatomic) NSInteger episodeOrder;
@property (readonly, getter=isHD, assign, nonatomic) BOOL hd;
@property (readonly, assign, nonatomic) NSUInteger videoWidth;
@property (readonly, assign, nonatomic) NSUInteger videoHeight;
@end

#ifdef __cplusplus
}
#endif
