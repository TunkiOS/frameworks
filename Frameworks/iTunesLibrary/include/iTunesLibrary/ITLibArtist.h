#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibArtist : NSObject {
@protected
    NSString *_name;
    NSString *_sortName;
    NSNumber *_persistentID;
}
@property (readonly, copy, nonatomic, nullable) NSString *name;
@property (readonly, copy, nonatomic, nullable) NSString *sortName;
@property (readonly, retain, nonatomic) NSNumber * _Nonnull persistentID;
@end

#ifdef __cplusplus
}
#endif
