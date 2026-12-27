// The menu action and the interaction that open content in a new window
// scene. They are written in Objective-C because their configuration
// providers are block types the generated declarations already name this
// way, and the action builds on UIAction's own configuration entry point.
//
// QUIRK: with no alternate action, an action in an app that shows one scene
// is hidden; with one, it takes the alternate's title and image and runs it.
// Observed by making both on Mac Catalyst 27 in an app with no scene
// manifest, pinned by testWindowSceneActivation in Tests/AppValueTests.swift.

#import <UIKit/UIKit.h>

static NSString *const UIWindowSceneActivationDefaultTitle = @"Open in New Window";

@interface UIWindowSceneActivationAction ()
@property (nonatomic, copy) NSString *givenTitle;
@property (nonatomic, copy) NSString *madeTitle;
@end

@implementation UIWindowSceneActivationAction
@synthesize givenTitle = _givenTitle;
@synthesize madeTitle = _madeTitle;

+ (instancetype)actionWithIdentifier:(UIActionIdentifier)identifier alternateAction:(UIAction *)alternateAction configurationProvider:(UIWindowSceneActivationActionConfigurationProvider)configurationProvider {
    UIWindowSceneActivationAction *action = [[self alloc] init];
    UIApplication *application = UIApplication.sharedApplication;
    BOOL single = !application.supportsMultipleScenes;
    NSString *title = alternateAction && single ? alternateAction.title : UIWindowSceneActivationDefaultTitle;
    UIImage *image = alternateAction && single ? alternateAction.image : [UIImage systemImageNamed:@"rectangle.badge.plus"];
    action.madeTitle = title;
    __weak UIWindowSceneActivationAction *weakAction = action;
    [action _compatConfigureWithTitle:title image:image identifier:identifier handler:^(UIAction *performed) {
        UIWindowSceneActivationAction *owner = weakAction;
        if (UIApplication.sharedApplication.supportsMultipleScenes || !alternateAction) {
            UIWindowSceneActivationConfiguration *configuration = owner ? configurationProvider(owner) : nil;
            if (!configuration) return;
            [UIApplication.sharedApplication requestSceneSessionActivation:nil
                                                              userActivity:configuration.userActivity
                                                                   options:configuration.options
                                                              errorHandler:nil];
        } else {
            [alternateAction performWithSender:performed.sender target:nil];
        }
    }];
    if (single && !alternateAction) action.attributes |= UIMenuElementAttributesHidden;
    return action;
}

+ (instancetype)_compatActionWithIdentifier:(UIActionIdentifier)identifier alternateAction:(UIAction *)alternateAction configurationProvider:(UIWindowSceneActivationActionConfigurationProvider)configurationProvider {
    return [self actionWithIdentifier:identifier alternateAction:alternateAction configurationProvider:configurationProvider];
}

// QUIRK: what the action does cannot be archived, so reading one raises NSInternalInconsistencyException, though
// writing one does not; observed on Mac Catalyst 27.0, pinned by runClassCreationTests.
- (instancetype)initWithCoder:(NSCoder *)coder {
    [NSException raise:NSInternalInconsistencyException
                format:@"%@ has a block, which an archive cannot keep: make it with actionWithIdentifier:alternateAction:configurationProvider:.", self.class];
    return nil;
}

- (NSString *)title {
    return self.givenTitle ?: self.madeTitle;
}

- (void)setTitle:(NSString *)title {
    self.givenTitle = title;
    [super setTitle:self.title];
}

@end

@implementation UIWindowSceneActivationInteraction {
    UIWindowSceneActivationInteractionConfigurationProvider _provider;
    void (^_errorHandler)(NSError *);
    __weak UIView *_view;
}

- (instancetype)initWithConfigurationProvider:(UIWindowSceneActivationInteractionConfigurationProvider)configurationProvider errorHandler:(void (^)(NSError *))errorHandler {
    if ((self = [super init])) {
        _provider = [configurationProvider copy];
        _errorHandler = [errorHandler copy];
    }
    return self;
}

- (UIView *)view {
    return _view;
}

- (void)willMoveToView:(UIView *)view {
}

- (void)didMoveToView:(UIView *)view {
    _view = view;
}

@end
