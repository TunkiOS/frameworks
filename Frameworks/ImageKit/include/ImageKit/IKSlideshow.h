#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>
#import <ImageKit/ImageKitBase.h>

@protocol IKSlideshowDataSource
- (NSUInteger)numberOfSlideshowItems;
- (id)slideshowItemAtIndex:(NSUInteger)index;
@optional
- (NSString *)nameOfSlideshowItemAtIndex:(NSUInteger)index;
- (BOOL)canExportSlideshowItemAtIndex:(NSUInteger)index toApplication:(NSString *)applicationBundleIdentifier;
- (void)slideshowWillStart;
- (void)slideshowDidStop;
- (void)slideshowDidChangeCurrentIndex:(NSUInteger)newIndex;
@end

@interface IKSlideshow : NSObject {
@private
    id _privateData;
}
@property NSTimeInterval autoPlayDelay;
+ (IKSlideshow *)sharedSlideshow;
- (void)runSlideshowWithDataSource:(id<IKSlideshowDataSource>)dataSource inMode:(NSString *)slideshowMode options:(NSDictionary *)slideshowOptions;
- (void)stopSlideshow:(id)sender;
- (void)reloadData;
- (void)reloadSlideshowItemAtIndex:(NSUInteger)index;
- (NSUInteger)indexOfCurrentSlideshowItem;
+ (BOOL)canExportToApplication:(NSString *)applicationBundleIdentifier;
+ (void)exportSlideshowItem:(id)item toApplication:(NSString *)applicationBundleIdentifier;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IKSlideshowModeImages;
extern NSString *const IKSlideshowModePDF;
extern NSString *const IKSlideshowModeOther;
extern NSString *const IKSlideshowWrapAround;
extern NSString *const IKSlideshowStartPaused;
extern NSString *const IKSlideshowStartIndex;
extern NSString *const IKSlideshowScreen;
extern NSString *const IKSlideshowAudioFile;
extern NSString *const IKSlideshowPDFDisplayBox;
extern NSString *const IKSlideshowPDFDisplayMode;
extern NSString *const IKSlideshowPDFDisplaysAsBook;
extern NSString *const IK_iPhotoBundleIdentifier;
extern NSString *const IK_ApertureBundleIdentifier;
extern NSString *const IK_MailBundleIdentifier;
extern NSString *const IK_PhotosBundleIdentifier;

#ifdef __cplusplus
}
#endif
