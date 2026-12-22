#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>

@class CIImage;
@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTMovieViewMovieBinding;
QTKIT_EXTERN NSString * const QTMovieViewControllerVisibleBinding;
QTKIT_EXTERN NSString * const QTMovieViewPreservesAspectRatioBinding;
QTKIT_EXTERN NSString * const QTMovieViewFillColorBinding;

@interface QTMovieView : NSView <NSCoding, NSUserInterfaceValidations>
- (nullable QTMovie *)movie;
- (void)setMovie:(nullable QTMovie *)movie;
- (BOOL)preservesAspectRatio;
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio;
- (nullable NSColor *)fillColor;
- (void)setFillColor:(nullable NSColor *)fillColor;
- (BOOL)isControllerVisible;
- (void)setControllerVisible:(BOOL)controllerVisible;
- (void)setShowsResizeIndicator:(BOOL)show;
- (BOOL)isBackButtonVisible;
- (void)setBackButtonVisible:(BOOL)state;
- (BOOL)isCustomButtonVisible;
- (void)setCustomButtonVisible:(BOOL)state;
- (BOOL)isHotSpotButtonVisible;
- (void)setHotSpotButtonVisible:(BOOL)state;
- (BOOL)areStepButtonsVisible;
- (void)setStepButtonsVisible:(BOOL)state;
- (BOOL)isTranslateButtonVisible;
- (void)setTranslateButtonVisible:(BOOL)state;
- (BOOL)isVolumeButtonVisible;
- (void)setVolumeButtonVisible:(BOOL)state;
- (BOOL)areZoomButtonsVisible;
- (void)setZoomButtonsVisible:(BOOL)state;
- (NSRect)movieBounds;
- (NSRect)movieControllerBounds;
- (float)controllerBarHeight;
- (void)play:(nullable id)sender;
- (void)pause:(nullable id)sender;
- (void)gotoBeginning:(nullable id)sender;
- (void)gotoEnd:(nullable id)sender;
- (void)gotoNextSelectionPoint:(nullable id)sender;
- (void)gotoPreviousSelectionPoint:(nullable id)sender;
- (void)gotoPosterFrame:(nullable id)sender;
- (void)stepForward:(nullable id)sender;
- (void)stepBackward:(nullable id)sender;
- (BOOL)isEditable;
- (void)setEditable:(BOOL)editable;
- (void)cut:(nullable id)sender;
- (void)copy:(nullable id)sender;
- (void)paste:(nullable id)sender;
- (void)selectAll:(nullable id)sender;
- (void)selectNone:(nullable id)sender;
- (void)delete:(nullable id)sender;
- (void)add:(nullable id)sender;
- (void)addScaled:(nullable id)sender;
- (void)replace:(nullable id)sender;
- (void)trim:(nullable id)sender;
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
@end

@interface NSObject (QTMovieView_Delegate)
- (nullable CIImage *)view:(QTMovieView *)view willDisplayImage:(CIImage *)image;
- (nullable NSMenu *)menuForEventDelegate:(NSEvent *)event;
@end

NS_ASSUME_NONNULL_END
