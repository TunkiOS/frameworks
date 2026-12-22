#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIMenu;

/// A set of menus built through menu builders: the main menu bar, or the
/// context menus.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMenuSystem : NSObject

/// The main menu bar's system.
@property (class, nonatomic, readonly) __kindof UIMenuSystem *mainSystem;
/// The context menus' system.
@property (class, nonatomic, readonly) __kindof UIMenuSystem *contextSystem;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// Makes the main system or the context system; the class properties call it.
- (instancetype)initForCompatMainSystem:(BOOL)main NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatMain:));

/// Has the menus built again, through the responders' menu builders, the
/// next time they are needed.
- (void)setNeedsRebuild;
/// Has the commands' state checked again, through the responders'
/// `validateCommand:`, the next time the menus are needed.
- (void)setNeedsRevalidate;

/// The main system's menu bar, built or checked again first if asked for;
/// nil for the context system. A platform layer shows it.
@property (nonatomic, readonly, nullable) UIMenu *_compatRootMenu;

@end

NS_ASSUME_NONNULL_END
