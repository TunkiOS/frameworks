#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>

@class CIImage;
@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// The movie that is shown, a `QTMovie`.
QTKIT_EXTERN NSString * const QTMovieViewMovieBinding;
/// Whether the controller bar is shown, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieViewControllerVisibleBinding;
/// Whether the movie keeps its shape, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieViewPreservesAspectRatioBinding;
/// What is around the movie, a color.
QTKIT_EXTERN NSString * const QTMovieViewFillColorBinding;

/// Shows a movie, with a bar under it to play it, and edits it.
///
/// The space bar plays and stops, the arrow keys step and change the volume, and holding Shift
/// selects. Undoing goes through the view's undo manager.
///
/// The movie, or what is selected in it, can be dragged out of the view. When the view can be
/// edited, a movie dropped on it is shown in place of the one there, or put into that one
/// where it is dropped on the bar's line.
@interface QTMovieView : NSView <NSCoding, NSUserInterfaceValidations>
/// The movie that is shown.
- (nullable QTMovie *)movie;
/// Shows another movie, or none, and lets go of the one before.
- (void)setMovie:(nullable QTMovie *)movie;
/// Whether the movie keeps its shape, with the fill color around it. At first it doesn't, and fills the view.
- (BOOL)preservesAspectRatio;
/// Keeps the movie's shape, or not.
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio;
/// What is drawn where the movie isn't: black at first.
- (nullable NSColor *)fillColor;
/// Changes what is around the movie. Nil draws nothing there.
- (void)setFillColor:(nullable NSColor *)fillColor;
/// Whether the bar that plays the movie is shown, as it is at first.
- (BOOL)isControllerVisible;
/// Shows the controller bar, or hides it and gives the movie its place.
- (void)setControllerVisible:(BOOL)controllerVisible;
/// Shows at the end of the bar that the window can be resized, or not.
- (void)setShowsResizeIndicator:(BOOL)show;
/// Whether the button to go back in QuickTime VR is shown. It does nothing here.
- (BOOL)isBackButtonVisible;
/// Shows or hides the button to go back.
- (void)setBackButtonVisible:(BOOL)state;
/// Whether the custom button is shown. It does nothing, as 64-bit programs could never hear of its clicks.
- (BOOL)isCustomButtonVisible;
/// Shows or hides the custom button.
- (void)setCustomButtonVisible:(BOOL)state;
/// Whether the button for hot spots in QuickTime VR is shown. It does nothing here.
- (BOOL)isHotSpotButtonVisible;
/// Shows or hides the button for hot spots.
- (void)setHotSpotButtonVisible:(BOOL)state;
/// Whether the buttons for the next picture and the one before are shown, as they are at first.
- (BOOL)areStepButtonsVisible;
/// Shows or hides the two step buttons.
- (void)setStepButtonsVisible:(BOOL)state;
/// Whether the button to move an object in QuickTime VR is shown. It does nothing here.
- (BOOL)isTranslateButtonVisible;
/// Shows or hides the button to move an object.
- (void)setTranslateButtonVisible:(BOOL)state;
/// Whether the volume button is shown, as it is at first.
- (BOOL)isVolumeButtonVisible;
/// Shows or hides the volume button.
- (void)setVolumeButtonVisible:(BOOL)state;
/// Whether the buttons to zoom in QuickTime VR are shown. They do nothing here.
- (BOOL)areZoomButtonsVisible;
/// Shows or hides the two zoom buttons.
- (void)setZoomButtonsVisible:(BOOL)state;
/// Where in the view the movie is, without the controller bar.
- (NSRect)movieBounds;
/// Where in the view the controller bar is. Empty when it is hidden.
- (NSRect)movieControllerBounds;
/// How high the controller bar is, or 0 when it is hidden.
- (float)controllerBarHeight;
/// Plays the movie from where it is.
- (void)play:(nullable id)sender;
/// Stops the movie where it is.
- (void)pause:(nullable id)sender;
/// Goes to the start. A movie that plays goes on from there.
- (void)gotoBeginning:(nullable id)sender;
/// Goes to the end, and stops there unless the movie loops.
- (void)gotoEnd:(nullable id)sender;
/// Goes to the next of the selection's ends and the movie's end.
- (void)gotoNextSelectionPoint:(nullable id)sender;
/// Goes to the last before now of the selection's ends and the movie's start.
- (void)gotoPreviousSelectionPoint:(nullable id)sender;
/// Goes to the picture that stands for the movie.
- (void)gotoPosterFrame:(nullable id)sender;
/// Stops, and shows the next picture.
- (void)stepForward:(nullable id)sender;
/// Stops, and shows the picture before.
- (void)stepBackward:(nullable id)sender;
/// Whether the movie can be edited in this view. At first it can't.
- (BOOL)isEditable;
/// Allows editing in this view, or not. The movie has an attribute of its own for that, and both have to allow it.
- (void)setEditable:(BOOL)editable;
/// Takes the selection out of the movie and puts it on the pasteboard. With nothing selected
/// that is the picture showing.
///
/// This and the other edits can be undone. They raise `QTMovieUneditableException` for a movie
/// that isn't editable, and do nothing when only the view isn't.
- (void)cut:(nullable id)sender;
/// Puts the selection, or the picture showing, on the pasteboard. The movie need not be editable.
- (void)copy:(nullable id)sender;
/// Puts the pasteboard's movie in at the current time, and selects it.
- (void)paste:(nullable id)sender;
/// Selects all of the movie.
- (void)selectAll:(nullable id)sender;
/// Selects nothing. The time stays as it is.
- (void)selectNone:(nullable id)sender;
/// The same as `cut:`.
- (void)delete:(nullable id)sender;
/// Lays the pasteboard's movie beside what is there, from the current time on.
- (void)add:(nullable id)sender;
/// Lays the pasteboard's movie beside the selection, faster or slower to fit it.
- (void)addScaled:(nullable id)sender;
/// Puts the pasteboard's movie in place of the selection, or of everything when nothing is selected.
- (void)replace:(nullable id)sender;
/// Takes out all but the selection, or all but the picture showing.
- (void)trim:(nullable id)sender;
/// Who is asked about pictures and menus. It isn't retained.
- (nullable id)delegate;
/// Sets who is asked.
- (void)setDelegate:(nullable id)delegate;
@end

/// What a movie view asks its delegate, when that has these methods.
@interface NSObject (QTMovieView_Delegate)
/// Returns the image to draw instead of a picture of the movie, or nil to draw that one.
- (nullable CIImage *)view:(QTMovieView *)view willDisplayImage:(CIImage *)image;
/// Returns the menu for a click with Control or the right button. Nil shows none.
- (nullable NSMenu *)menuForEventDelegate:(NSEvent *)event;
@end

NS_ASSUME_NONNULL_END
