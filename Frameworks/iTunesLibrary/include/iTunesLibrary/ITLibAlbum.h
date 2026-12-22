#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

@class ITLibArtist;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibAlbum : NSObject {
@protected
    NSString *_title;
    NSString *_sortTitle;
    BOOL _compilation;
    NSUInteger _discCount;
    NSUInteger _discNumber;
    NSInteger _rating;
    BOOL _ratingComputed;
    BOOL _gapless;
    NSUInteger _trackCount;
    NSString *_albumArtist;
    NSString *_sortAlbumArtist;
    NSNumber *_persistentID;
}
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic, nullable) NSString *sortTitle;
@property (readonly, getter=isCompilation, assign, nonatomic) BOOL compilation;
@property (readonly, retain, nonatomic, nullable) ITLibArtist *artist API_UNAVAILABLE(ios);
@property (readonly, assign, nonatomic) NSUInteger discCount;
@property (readonly, assign, nonatomic) NSUInteger discNumber;
@property (readonly, assign, nonatomic) NSInteger rating;
@property (readonly, getter=isRatingComputed, assign, nonatomic) BOOL ratingComputed;
@property (readonly, getter=isGapless, assign, nonatomic) BOOL gapless;
@property (readonly, assign, nonatomic) NSUInteger trackCount;
@property (readonly, copy, nonatomic, nullable) NSString *albumArtist;
@property (readonly, copy, nonatomic, nullable) NSString *sortAlbumArtist;
@property (readonly, retain, nonatomic) NSNumber * _Nonnull persistentID;
@end

#ifdef __cplusplus
}
#endif
