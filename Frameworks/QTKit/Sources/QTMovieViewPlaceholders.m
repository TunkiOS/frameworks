// The members of QTMovieView.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTMovieView

- (QTMovie *)movie { QTKitPlaceholder("-[QTMovieView movie]"); }
- (void)setMovie:(QTMovie *)movie { QTKitPlaceholder("-[QTMovieView setMovie:]"); }
- (BOOL)preservesAspectRatio { QTKitPlaceholder("-[QTMovieView preservesAspectRatio]"); }
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio { QTKitPlaceholder("-[QTMovieView setPreservesAspectRatio:]"); }
- (NSColor *)fillColor { QTKitPlaceholder("-[QTMovieView fillColor]"); }
- (void)setFillColor:(NSColor *)fillColor { QTKitPlaceholder("-[QTMovieView setFillColor:]"); }
- (BOOL)isControllerVisible { QTKitPlaceholder("-[QTMovieView isControllerVisible]"); }
- (void)setControllerVisible:(BOOL)controllerVisible { QTKitPlaceholder("-[QTMovieView setControllerVisible:]"); }
- (void)setShowsResizeIndicator:(BOOL)show { QTKitPlaceholder("-[QTMovieView setShowsResizeIndicator:]"); }
- (BOOL)isBackButtonVisible { QTKitPlaceholder("-[QTMovieView isBackButtonVisible]"); }
- (void)setBackButtonVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setBackButtonVisible:]"); }
- (BOOL)isCustomButtonVisible { QTKitPlaceholder("-[QTMovieView isCustomButtonVisible]"); }
- (void)setCustomButtonVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setCustomButtonVisible:]"); }
- (BOOL)isHotSpotButtonVisible { QTKitPlaceholder("-[QTMovieView isHotSpotButtonVisible]"); }
- (void)setHotSpotButtonVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setHotSpotButtonVisible:]"); }
- (BOOL)areStepButtonsVisible { QTKitPlaceholder("-[QTMovieView areStepButtonsVisible]"); }
- (void)setStepButtonsVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setStepButtonsVisible:]"); }
- (BOOL)isTranslateButtonVisible { QTKitPlaceholder("-[QTMovieView isTranslateButtonVisible]"); }
- (void)setTranslateButtonVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setTranslateButtonVisible:]"); }
- (BOOL)isVolumeButtonVisible { QTKitPlaceholder("-[QTMovieView isVolumeButtonVisible]"); }
- (void)setVolumeButtonVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setVolumeButtonVisible:]"); }
- (BOOL)areZoomButtonsVisible { QTKitPlaceholder("-[QTMovieView areZoomButtonsVisible]"); }
- (void)setZoomButtonsVisible:(BOOL)state { QTKitPlaceholder("-[QTMovieView setZoomButtonsVisible:]"); }
- (NSRect)movieBounds { QTKitPlaceholder("-[QTMovieView movieBounds]"); }
- (NSRect)movieControllerBounds { QTKitPlaceholder("-[QTMovieView movieControllerBounds]"); }
- (float)controllerBarHeight { QTKitPlaceholder("-[QTMovieView controllerBarHeight]"); }
- (void)play:(id)sender { QTKitPlaceholder("-[QTMovieView play:]"); }
- (void)pause:(id)sender { QTKitPlaceholder("-[QTMovieView pause:]"); }
- (void)gotoBeginning:(id)sender { QTKitPlaceholder("-[QTMovieView gotoBeginning:]"); }
- (void)gotoEnd:(id)sender { QTKitPlaceholder("-[QTMovieView gotoEnd:]"); }
- (void)gotoNextSelectionPoint:(id)sender { QTKitPlaceholder("-[QTMovieView gotoNextSelectionPoint:]"); }
- (void)gotoPreviousSelectionPoint:(id)sender { QTKitPlaceholder("-[QTMovieView gotoPreviousSelectionPoint:]"); }
- (void)gotoPosterFrame:(id)sender { QTKitPlaceholder("-[QTMovieView gotoPosterFrame:]"); }
- (void)stepForward:(id)sender { QTKitPlaceholder("-[QTMovieView stepForward:]"); }
- (void)stepBackward:(id)sender { QTKitPlaceholder("-[QTMovieView stepBackward:]"); }
- (BOOL)isEditable { QTKitPlaceholder("-[QTMovieView isEditable]"); }
- (void)setEditable:(BOOL)editable { QTKitPlaceholder("-[QTMovieView setEditable:]"); }
- (void)cut:(id)sender { QTKitPlaceholder("-[QTMovieView cut:]"); }
- (void)copy:(id)sender { QTKitPlaceholder("-[QTMovieView copy:]"); }
- (void)paste:(id)sender { QTKitPlaceholder("-[QTMovieView paste:]"); }
- (void)selectAll:(id)sender { QTKitPlaceholder("-[QTMovieView selectAll:]"); }
- (void)selectNone:(id)sender { QTKitPlaceholder("-[QTMovieView selectNone:]"); }
- (void)delete:(id)sender { QTKitPlaceholder("-[QTMovieView delete:]"); }
- (void)add:(id)sender { QTKitPlaceholder("-[QTMovieView add:]"); }
- (void)addScaled:(id)sender { QTKitPlaceholder("-[QTMovieView addScaled:]"); }
- (void)replace:(id)sender { QTKitPlaceholder("-[QTMovieView replace:]"); }
- (void)trim:(id)sender { QTKitPlaceholder("-[QTMovieView trim:]"); }
- (id)delegate { QTKitPlaceholder("-[QTMovieView delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTMovieView setDelegate:]"); }
- (void)encodeWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTMovieView encodeWithCoder:]"); }
- (instancetype)initWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTMovieView initWithCoder:]"); }
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item { QTKitPlaceholder("-[QTMovieView validateUserInterfaceItem:]"); }

@end
