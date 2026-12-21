#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSFont.h>

@class NSFontDescriptor, NSFontPanel, NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// The application's font manager: it knows the font families and their
/// faces, converts fonts by trait, weight, size and family, keeps the font
/// of the selection, and sends its action (changeFont:) when the user picks
/// a change from the Font menu. The families it knows are Helvetica, Menlo
/// and the system fonts.
@interface NSFontManager : NSObject

/// The class the shared manager is made from, if it is a font manager class.
+ (void)setFontManagerFactory:(nullable Class)factoryId;
/// The class the font panel is made from. Kept: there is no font panel here.
+ (void)setFontPanelFactory:(nullable Class)factoryId;
/// The application's font manager, made from the factory class on first use.
@property (class, readonly, strong) NSFontManager *sharedFontManager NS_SWIFT_NAME(shared);

/// Whether the selection holds more than one font.
@property (readonly, getter=isMultiple) BOOL multiple;
/// The font of the selection, as last set.
@property (readonly, strong, nullable) NSFont *selectedFont;
/// Records the font of the selection and whether it holds others.
- (void)setSelectedFont:(NSFont *)fontObj isMultiple:(BOOL)flag;
/// Keeps the application's Font menu.
- (void)setFontMenu:(NSMenu *)newMenu;
/// The Font menu that was set.
- (nullable NSMenu *)fontMenu:(BOOL)create;
/// The font panel; there is none here, so nil.
- (nullable NSFontPanel *)fontPanel:(BOOL)create;

/// The face of a family nearest the weight with the traits, at the size; nil for an unknown family.
- (nullable NSFont *)fontWithFamily:(NSString *)family traits:(NSFontTraitMask)traits weight:(NSInteger)weight size:(CGFloat)size;
/// The traits of the font: bold, italic, fixed pitch and the like.
- (NSFontTraitMask)traitsOfFont:(NSFont *)fontObj;
/// The weight of the font, from 0 to 15, 5 being regular and 9 bold.
- (NSInteger)weightOfFont:(NSFont *)fontObj;
/// Whether the font of the name has all the traits.
- (BOOL)fontNamed:(NSString *)fName hasTraits:(NSFontTraitMask)someTraits;
/// The PostScript names of every known font.
@property (readonly, copy) NSArray<NSString *> *availableFonts;
/// The names of the known families.
@property (readonly, copy) NSArray<NSString *> *availableFontFamilies;
/// The faces of a family, each as its name, style, weight and traits; nil for an unknown family.
- (nullable NSArray<NSArray *> *)availableMembersOfFontFamily:(NSString *)fam;
/// The names of the known fonts that have all the traits.
- (nullable NSArray<NSString *> *)availableFontNamesWithTraits:(NSFontTraitMask)someTraits;
/// The names of the known fonts of the family a descriptor names.
- (nullable NSArray *)availableFontNamesMatchingFontDescriptor:(NSFontDescriptor *)descriptor;
/// The name of a face to show: the face, or the family without one.
- (NSString *)localizedNameForFamily:(NSString *)family face:(nullable NSString *)faceKey;

/// The font changed by the action being sent: a trait added or removed, a point bigger or smaller, heavier or lighter. With no action under way, the font itself.
- (NSFont *)convertFont:(NSFont *)fontObj;
/// The font at another size.
- (NSFont *)convertFont:(NSFont *)fontObj toSize:(CGFloat)size;
/// The font of the name at the font's size, or nil.
- (nullable NSFont *)convertFont:(NSFont *)fontObj toFace:(NSString *)typeface;
/// The face of another family with the same traits and weight; the font itself when the family is unknown.
- (NSFont *)convertFont:(NSFont *)fontObj toFamily:(NSString *)family;
/// The font with a trait added, or taken off for the unbold and unitalic masks.
- (NSFont *)convertFont:(NSFont *)fontObj toHaveTrait:(NSFontTraitMask)trait;
/// The font with a trait taken off.
- (NSFont *)convertFont:(NSFont *)fontObj toNotHaveTrait:(NSFontTraitMask)trait;
/// The font one weight heavier or lighter in its family.
- (NSFont *)convertWeight:(BOOL)upFlag ofFont:(NSFont *)fontObj;
/// The traits as the action being sent changes them; unchanged here.
- (NSFontTraitMask)convertFontTraits:(NSFontTraitMask)traits;

/// Whether the font panel and menu are enabled. Kept.
@property (getter=isEnabled) BOOL enabled;
/// The message sent when the font is to change; changeFont: at first.
@property SEL action;
/// Where the action goes; nil for the responder chain.
@property (weak, nullable) id target;
/// The delegate. Kept.
@property (assign, nullable) id delegate;
/// Sends the action to the target or along the responder chain; whether something took it. The action under way ends.
- (BOOL)sendAction;
/// The action under way.
@property (readonly) NSFontAction currentFontAction;

/// Records the attributes of the selection.
- (void)setSelectedAttributes:(NSDictionary<NSString *, id> *)attributes isMultiple:(BOOL)flag;
/// The attributes as the action being sent changes them; unchanged here.
- (NSDictionary<NSString *, id> *)convertAttributes:(NSDictionary<NSString *, id> *)attributes;

/// The names of the font collections: the standard ones and those added.
@property (readonly, copy) NSArray *collectionNames;
/// The descriptors in a collection that was added; nil for others.
- (nullable NSArray *)fontDescriptorsInCollection:(NSString *)collectionNames;
/// Adds an empty collection; whether it was added.
- (BOOL)addCollection:(NSString *)collectionName options:(NSFontCollectionOptions)collectionOptions;
/// Removes a collection that was added; whether there was one.
- (BOOL)removeCollection:(NSString *)collectionName;
/// Adds descriptors to a collection that was added.
- (void)addFontDescriptors:(NSArray *)descriptors toCollection:(NSString *)collectionName;
/// Takes a descriptor out of a collection.
- (void)removeFontDescriptor:(NSFontDescriptor *)descriptor fromCollection:(NSString *)collection;

/// Adds the trait the sender's tag names to the selection's font: the action is sent with that change under way.
- (void)addFontTrait:(nullable id)sender;
/// Takes the trait the sender's tag names off the selection's font.
- (void)removeFontTrait:(nullable id)sender;
/// Sends the action with the change the sender's tag names: bigger, smaller, heavier or lighter.
- (void)modifyFont:(nullable id)sender;
/// Sends the action with the font panel's change under way; there is no panel, so fonts stay as they are.
- (void)modifyFontViaPanel:(nullable id)sender;
/// Shows the font panel; there is none here.
- (void)orderFrontFontPanel:(nullable id)sender;
/// Shows the styles panel; there is none here.
- (void)orderFrontStylesPanel:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
