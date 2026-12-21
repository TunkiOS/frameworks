#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Identifies an appearance by name.
typedef NSString * NSAppearanceName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSAppearance.Name);

/// An appearance that governs AppKit's drawing.
API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(macCatalyst)
@interface NSAppearance : NSObject <NSSecureCoding>
/// The appearance's identifier.
@property (readonly, copy) NSAppearanceName name API_AVAILABLE(macos(10.9));
/// The current appearance for the calling thread.
@property (class, null_resettable, strong) NSAppearance *currentAppearance API_DEPRECATED("Use currentDrawingAppearance or performAsCurrentDrawingAppearance:", macos(10.9, 12.0));
/// The appearance used by drawing on the calling thread.
@property (class, readonly, strong) NSAppearance *currentDrawingAppearance API_AVAILABLE(macos(11.0));
/// Executes a block with the receiver's drawing appearance.
- (void)performAsCurrentDrawingAppearance:(void (NS_NOESCAPE ^)(void))block API_AVAILABLE(macos(11.0));
/// Creates an appearance for the name and bundle.
- (nullable instancetype)initWithAppearanceNamed:(NSAppearanceName)name bundle:(nullable NSBundle *)bundle NS_DESIGNATED_INITIALIZER;
/// Restores an encoded appearance.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Whether the appearance allows vibrant drawing.
@property (readonly) BOOL allowsVibrancy API_AVAILABLE(macos(10.10));
/// Selects the most closely matching appearance name.
- (nullable NSAppearanceName)bestMatchFromAppearancesWithNames:(NSArray<NSAppearanceName> *)appearances API_AVAILABLE(macos(10.14));
@end

@interface NSAppearance (AppearanceFactories)
/// Returns the named appearance.
+ (nullable NSAppearance *)appearanceNamed:(NSAppearanceName)name API_AVAILABLE(macos(10.9));
@end

/// The default light appearance.
extern NSAppearanceName const NSAppearanceNameAqua API_AVAILABLE(macos(10.9));
/// The default dark appearance.
extern NSAppearanceName const NSAppearanceNameDarkAqua API_AVAILABLE(macos(10.14));
/// The legacy light content appearance.
extern NSAppearanceName const NSAppearanceNameLightContent API_DEPRECATED("Use NSAppearanceNameAqua", macos(10.9,10.10));
/// The vibrant dark appearance.
extern NSAppearanceName const NSAppearanceNameVibrantDark API_AVAILABLE(macos(10.10));
/// The vibrant light appearance.
extern NSAppearanceName const NSAppearanceNameVibrantLight API_AVAILABLE(macos(10.10));
/// The high-contrast light appearance.
extern NSAppearanceName const NSAppearanceNameAccessibilityHighContrastAqua API_AVAILABLE(macos(10.14));
/// The high-contrast dark appearance.
extern NSAppearanceName const NSAppearanceNameAccessibilityHighContrastDarkAqua API_AVAILABLE(macos(10.14));
/// The high-contrast vibrant light appearance.
extern NSAppearanceName const NSAppearanceNameAccessibilityHighContrastVibrantLight API_AVAILABLE(macos(10.14));
/// The high-contrast vibrant dark appearance.
extern NSAppearanceName const NSAppearanceNameAccessibilityHighContrastVibrantDark API_AVAILABLE(macos(10.14));

/// An object whose appearance may be customized.
@protocol NSAppearanceCustomization <NSObject>
@required
/// The explicitly assigned appearance, or nil to inherit one.
@property (nullable, strong) NSAppearance *appearance API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(macCatalyst);
/// The appearance resolved through inheritance.
@property (readonly, strong) NSAppearance *effectiveAppearance API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
