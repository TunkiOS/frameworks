#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <iTunesLibrary/ITLibDefines.h>

@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ITLibArtworkFormat : NSUInteger;
typedef enum ITLibArtworkFormat ITLibArtworkFormat;

enum API_UNAVAILABLE(ios) ITLibArtworkFormat : NSUInteger {
    ITLibArtworkFormatNone = 0,
    ITLibArtworkFormatBitmap = 1,
    ITLibArtworkFormatJPEG = 2,
    ITLibArtworkFormatJPEG2000 = 3,
    ITLibArtworkFormatGIF = 4,
    ITLibArtworkFormatPNG = 5,
    ITLibArtworkFormatBMP = 6,
    ITLibArtworkFormatTIFF = 7,
    ITLibArtworkFormatPICT = 8
};

API_UNAVAILABLE(ios) __attribute__((visibility("default")))
@interface ITLibArtwork : NSObject {
@protected
    void *_impl;
    NSImage *_cachedImage;
}
@property (readonly, retain, nonatomic, nullable) NSImage *image;
@property (readonly, retain, nonatomic, nullable) NSData *imageData;
@property (readonly, assign, nonatomic) ITLibArtworkFormat imageDataFormat;
@end

#ifdef __cplusplus
}
#endif
