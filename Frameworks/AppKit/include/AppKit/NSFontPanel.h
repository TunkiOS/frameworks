#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSPanel.h>

@class NSFont;
@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The panel the user picks fonts in. There are no font panel controls
/// here, so the shared panel is never shown; it keeps the font it is told
/// about and gives fonts back unchanged.
NS_SWIFT_UI_ACTOR
@interface NSFontPanel : NSPanel
/// The panel every caller shares, made when first asked for.
@property (class, readonly, strong) NSFontPanel *sharedFontPanel NS_SWIFT_NAME(shared);
/// Whether the shared panel has been made.
@property (class, readonly) BOOL sharedFontPanelExists;
/// A view the program adds to the panel.
@property (nullable, strong) NSView *accessoryView;
/// Tells the panel the selection's font, and whether the selection has more than one.
- (void)setPanelFont:(NSFont *)fontObj isMultiple:(BOOL)flag;
/// The font changed by the panel's choices: unchanged, as nothing is chosen here.
- (NSFont *)panelConvertFont:(NSFont *)fontObj NS_SWIFT_NAME(convert(_:));
/// Whether the panel's controls respond; yes by default.
@property (getter=isEnabled) BOOL enabled;
/// Reads the default font families again; there are none to read here.
- (void)reloadDefaultFontFamilies;
/// Whether the panel works while a modal window runs: always, whatever is set.
@property BOOL worksWhenModal;
@end

NS_ASSUME_NONNULL_END
