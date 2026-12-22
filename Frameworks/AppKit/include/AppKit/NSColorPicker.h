#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColorPanel, NSImage, NSButtonCell, NSColorList;

NS_ASSUME_NONNULL_BEGIN

/// The base of the color panel's pickers: it keeps its panel and answers the
/// panel's questions with defaults a subclass can change.
API_UNAVAILABLE(macCatalyst)
@interface NSColorPicker : NSObject

/// Makes a picker for the panel; the mask says which modes the panel shows.
- (nullable instancetype)initWithPickerMask:(NSUInteger)mask colorPanel:(NSColorPanel *)owningColorPanel;
/// The panel the picker is in.
@property (readonly, strong) NSColorPanel *colorPanel;
/// The image of the picker's button: the image in the picker's bundle named after its class.
@property (readonly, strong) NSImage *provideNewButtonImage;
/// Puts the image on the button cell.
- (void)insertNewButtonImage:(NSImage *)newButtonImage in:(NSButtonCell *)buttonCell;
/// The picker's view changed size; nothing to do by default.
- (void)viewSizeChanged:(nullable id)sender;
/// A color list was added to the panel; nothing to do by default.
- (void)attachColorList:(NSColorList *)colorList;
/// A color list was taken from the panel; nothing to do by default.
- (void)detachColorList:(NSColorList *)colorList;
/// The panel changed mode; nothing to do by default.
- (void)setMode:(NSColorPanelMode)mode;
/// The tool tip of the picker's button: its class name.
@property (readonly, copy) NSString *buttonToolTip;
/// The least size of the picker's view: the size of the view provideNewView: gives.
@property (readonly) NSSize minContentSize;
/// The panel showed or hid its opacity control; nothing to do by default.
- (void)alphaControlAddedOrRemoved:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
