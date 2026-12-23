#import <UIKit/UIKit.h>

// The old alert view and action sheet. Each keeps its buttons as a list of titles and is shown through an alert
// controller presented over the key window's front controller; choosing an action there is choosing the button
// at its index. Written in Objective-C, as their initializers take a nil-terminated list of titles.

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

// The controller an alert is presented from: the front one over the key window's root.
static UIViewController *LegacyAlertPresenter(void) {
    UIApplication *application = [UIApplication sharedApplication];
    UIWindow *window = application.keyWindow;
    if (!window) {
        for (UIScene *scene in application.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                window = ((UIWindowScene *)scene).windows.firstObject;
                if (window) break;
            }
        }
    }
    UIViewController *front = window.rootViewController;
    while (front.presentedViewController) front = front.presentedViewController;
    return front;
}

// The title list's title at an index; a missing index raises NSRangeException, as the system's does.
static NSString *LegacyAlertTitle(NSArray<NSString *> *titles, NSInteger index) {
    if (index < 0 || index >= (NSInteger)titles.count) {
        [NSException raise:NSRangeException format:@"*** -[__NSArrayM objectAtIndex:]: index %ld beyond bounds", (long)index];
    }
    return titles[(NSUInteger)index];
}

// Adds a title to a list; a missing title raises NSInternalInconsistencyException.
static NSInteger LegacyAlertAdd(NSMutableArray<NSString *> *titles, NSString *title, NSString *owner) {
    if (!title) {
        [NSException raise:NSInternalInconsistencyException format:@"%@: Buttons added must have a title.", owner];
    }
    [titles addObject:[title copy]];
    return (NSInteger)titles.count - 1;
}

@implementation UIAlertView {
    NSMutableArray<NSString *> *_titles;
    NSMutableArray<UITextField *> *_fields;
    UIAlertController *_shown;
    NSInteger _cancelIndex;
    NSInteger _firstOtherIndex;
    UIAlertViewStyle _style;
    __weak id _delegate;
    NSString *_title;
    NSString *_message;
}

- (instancetype)initWithTitle:(NSString *)title message:(NSString *)message delegate:(id)delegate cancelButtonTitle:(NSString *)cancelButtonTitle otherButtonTitles:(NSString *)otherButtonTitles, ... {
    self = [self initWithFrame:CGRectZero];
    if (!self) return nil;
    _title = [title copy];
    _message = [message copy];
    _delegate = delegate;
    if (cancelButtonTitle) _cancelIndex = LegacyAlertAdd(_titles, cancelButtonTitle, @"UIAlertView");
    if (otherButtonTitles) {
        _firstOtherIndex = LegacyAlertAdd(_titles, otherButtonTitles, @"UIAlertView");
        va_list list;
        va_start(list, otherButtonTitles);
        NSString *next;
        while ((next = va_arg(list, NSString *))) LegacyAlertAdd(_titles, next, @"UIAlertView");
        va_end(list);
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) [self setUpAlert];
    return self;
}

// Views are not read from archives here: an archived alert is an empty one.
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithFrame:CGRectZero];
}

- (instancetype)init {
    return [self initWithFrame:CGRectZero];
}

- (void)setUpAlert {
    _titles = [NSMutableArray array];
    _fields = [NSMutableArray array];
    _cancelIndex = -1;
    _firstOtherIndex = -1;
}

- (id)delegate { return _delegate; }
- (void)setDelegate:(id)delegate { _delegate = delegate; }
- (NSString *)title { return _title; }
- (void)setTitle:(NSString *)title { _title = [title copy]; }
- (NSString *)message { return _message; }
- (void)setMessage:(NSString *)message { _message = [message copy]; }

- (NSInteger)addButtonWithTitle:(NSString *)title {
    return LegacyAlertAdd(_titles, title, @"UIAlertView");
}

- (NSString *)buttonTitleAtIndex:(NSInteger)buttonIndex {
    return LegacyAlertTitle(_titles, buttonIndex);
}

- (NSInteger)numberOfButtons { return (NSInteger)_titles.count; }
- (NSInteger)cancelButtonIndex { return _cancelIndex; }
- (void)setCancelButtonIndex:(NSInteger)cancelButtonIndex { _cancelIndex = cancelButtonIndex; }
- (NSInteger)firstOtherButtonIndex { return _firstOtherIndex; }
- (BOOL)isVisible { return _shown != nil; }

- (UIAlertViewStyle)alertViewStyle { return _style; }

// QUIRK: the fields exist as soon as the style is set: a login style has a plain "Login" field and a secure
// "Password" field, a secure style one secure "Password" field; observed on Mac Catalyst 27.0, pinned by
// testLegacyAlerts.
- (void)setAlertViewStyle:(UIAlertViewStyle)alertViewStyle {
    _style = alertViewStyle;
    [_fields removeAllObjects];
    switch (alertViewStyle) {
    case UIAlertViewStyleDefault:
        break;
    case UIAlertViewStyleSecureTextInput:
        [_fields addObject:[self fieldWithPlaceholder:@"Password" secure:YES]];
        break;
    case UIAlertViewStylePlainTextInput:
        [_fields addObject:[self fieldWithPlaceholder:nil secure:NO]];
        break;
    case UIAlertViewStyleLoginAndPasswordInput:
        [_fields addObject:[self fieldWithPlaceholder:@"Login" secure:NO]];
        [_fields addObject:[self fieldWithPlaceholder:@"Password" secure:YES]];
        break;
    }
}

- (UITextField *)fieldWithPlaceholder:(NSString *)placeholder secure:(BOOL)secure {
    UITextField *field = [[UITextField alloc] initWithFrame:CGRectZero];
    field.placeholder = placeholder;
    field.secureTextEntry = secure;
    return field;
}

- (UITextField *)textFieldAtIndex:(NSInteger)textFieldIndex {
    if (textFieldIndex < 0 || textFieldIndex >= (NSInteger)_fields.count) return nil;
    return _fields[(NSUInteger)textFieldIndex];
}

- (void)show {
    if (_shown) return;
    UIViewController *presenter = LegacyAlertPresenter();
    UIAlertController *controller = [UIAlertController alertControllerWithTitle:_title message:_message
                                                                 preferredStyle:UIAlertControllerStyleAlert];
    for (UITextField *field in _fields) {
        [controller addTextFieldWithConfigurationHandler:^(UITextField *shownField) {
            shownField.placeholder = field.placeholder;
            shownField.secureTextEntry = field.secureTextEntry;
            shownField.text = field.text;
        }];
    }
    __weak UIAlertView *weakSelf = self;
    [_titles enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
        UIAlertActionStyle style = (NSInteger)index == self->_cancelIndex ? UIAlertActionStyleCancel : UIAlertActionStyleDefault;
        [controller addAction:[UIAlertAction actionWithTitle:title style:style handler:^(UIAlertAction *action) {
            [weakSelf choseButtonAtIndex:(NSInteger)index];
        }]];
    }];
    _shown = controller;
    id delegate = _delegate;
    if ([delegate respondsToSelector:@selector(willPresentAlertView:)]) [delegate willPresentAlertView:self];
    [presenter presentViewController:controller animated:YES completion:nil];
    if ([delegate respondsToSelector:@selector(didPresentAlertView:)]) [delegate didPresentAlertView:self];
}

// A button was chosen in the shown controller, which dismisses itself.
- (void)choseButtonAtIndex:(NSInteger)index {
    UIAlertController *controller = _shown;
    [controller.textFields enumerateObjectsUsingBlock:^(UITextField *shownField, NSUInteger i, BOOL *stop) {
        if (i < self->_fields.count) self->_fields[i].text = shownField.text;
    }];
    id delegate = _delegate;
    if ([delegate respondsToSelector:@selector(alertView:clickedButtonAtIndex:)]) [delegate alertView:self clickedButtonAtIndex:index];
    [self finishWithButtonIndex:index dismissing:NO animated:YES];
}

- (void)dismissWithClickedButtonIndex:(NSInteger)buttonIndex animated:(BOOL)animated {
    [self finishWithButtonIndex:buttonIndex dismissing:YES animated:animated];
}

- (void)finishWithButtonIndex:(NSInteger)index dismissing:(BOOL)dismissing animated:(BOOL)animated {
    UIAlertController *controller = _shown;
    if (!controller) return;
    id delegate = _delegate;
    if ([delegate respondsToSelector:@selector(alertView:willDismissWithButtonIndex:)]) [delegate alertView:self willDismissWithButtonIndex:index];
    _shown = nil;
    if (dismissing && controller.presentingViewController) [controller dismissViewControllerAnimated:animated completion:nil];
    if ([delegate respondsToSelector:@selector(alertView:didDismissWithButtonIndex:)]) [delegate alertView:self didDismissWithButtonIndex:index];
}

@end

@implementation UIActionSheet {
    NSMutableArray<NSString *> *_titles;
    UIAlertController *_shown;
    NSInteger _cancelIndex;
    NSInteger _destructiveIndex;
    NSInteger _firstOtherIndex;
    UIActionSheetStyle _style;
    __weak id<UIActionSheetDelegate> _delegate;
    NSString *_title;
}

// QUIRK: the cancel button comes after the other buttons, the destructive one before them, and the style reads
// UIActionSheetStyleDefault, not automatic; observed on Mac Catalyst 27.0, pinned by testLegacyAlerts.
- (instancetype)initWithTitle:(NSString *)title delegate:(id<UIActionSheetDelegate>)delegate cancelButtonTitle:(NSString *)cancelButtonTitle destructiveButtonTitle:(NSString *)destructiveButtonTitle otherButtonTitles:(NSString *)otherButtonTitles, ... {
    self = [self initWithFrame:CGRectZero];
    if (!self) return nil;
    _title = [title copy];
    _delegate = delegate;
    if (destructiveButtonTitle) _destructiveIndex = LegacyAlertAdd(_titles, destructiveButtonTitle, @"UIActionSheet");
    if (otherButtonTitles) {
        _firstOtherIndex = LegacyAlertAdd(_titles, otherButtonTitles, @"UIActionSheet");
        va_list list;
        va_start(list, otherButtonTitles);
        NSString *next;
        while ((next = va_arg(list, NSString *))) LegacyAlertAdd(_titles, next, @"UIActionSheet");
        va_end(list);
    }
    if (cancelButtonTitle) _cancelIndex = LegacyAlertAdd(_titles, cancelButtonTitle, @"UIActionSheet");
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) [self setUpSheet];
    return self;
}

// Views are not read from archives here: an archived sheet is an empty one.
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithFrame:CGRectZero];
}

- (instancetype)init {
    return [self initWithFrame:CGRectZero];
}

- (void)setUpSheet {
    _titles = [NSMutableArray array];
    _cancelIndex = -1;
    _destructiveIndex = -1;
    _firstOtherIndex = -1;
    _style = UIActionSheetStyleDefault;
}

- (id<UIActionSheetDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<UIActionSheetDelegate>)delegate { _delegate = delegate; }
- (NSString *)title { return _title; }
- (void)setTitle:(NSString *)title { _title = [title copy]; }
- (UIActionSheetStyle)actionSheetStyle { return _style; }
- (void)setActionSheetStyle:(UIActionSheetStyle)actionSheetStyle { _style = actionSheetStyle; }

- (NSInteger)addButtonWithTitle:(NSString *)title {
    return LegacyAlertAdd(_titles, title, @"UIActionSheet");
}

- (NSString *)buttonTitleAtIndex:(NSInteger)buttonIndex {
    return LegacyAlertTitle(_titles, buttonIndex);
}

- (NSInteger)numberOfButtons { return (NSInteger)_titles.count; }
- (NSInteger)cancelButtonIndex { return _cancelIndex; }
- (void)setCancelButtonIndex:(NSInteger)cancelButtonIndex { _cancelIndex = cancelButtonIndex; }
- (NSInteger)destructiveButtonIndex { return _destructiveIndex; }
- (void)setDestructiveButtonIndex:(NSInteger)destructiveButtonIndex { _destructiveIndex = destructiveButtonIndex; }
- (NSInteger)firstOtherButtonIndex { return _firstOtherIndex; }
- (BOOL)isVisible { return _shown != nil; }

- (void)showFromToolbar:(UIToolbar *)view { [self showPointingAt:view rect:view.bounds item:nil]; }
- (void)showFromTabBar:(UITabBar *)view { [self showPointingAt:view rect:view.bounds item:nil]; }
- (void)showFromBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated { [self showPointingAt:nil rect:CGRectNull item:item]; }
- (void)showFromRect:(CGRect)rect inView:(UIView *)view animated:(BOOL)animated { [self showPointingAt:view rect:rect item:nil]; }
- (void)showInView:(UIView *)view { [self showPointingAt:view rect:view.bounds item:nil]; }

- (void)showPointingAt:(UIView *)view rect:(CGRect)rect item:(UIBarButtonItem *)item {
    if (_shown) return;
    UIViewController *presenter = LegacyAlertPresenter();
    UIAlertController *controller = [UIAlertController alertControllerWithTitle:_title message:nil
                                                                 preferredStyle:UIAlertControllerStyleActionSheet];
    __weak UIActionSheet *weakSelf = self;
    [_titles enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
        UIAlertActionStyle style = UIAlertActionStyleDefault;
        if ((NSInteger)index == self->_cancelIndex) style = UIAlertActionStyleCancel;
        else if ((NSInteger)index == self->_destructiveIndex) style = UIAlertActionStyleDestructive;
        [controller addAction:[UIAlertAction actionWithTitle:title style:style handler:^(UIAlertAction *action) {
            [weakSelf choseButtonAtIndex:(NSInteger)index];
        }]];
    }];
    UIPopoverPresentationController *popover = controller.popoverPresentationController;
    if (item) popover.barButtonItem = item;
    else if (view) { popover.sourceView = view; popover.sourceRect = rect; }
    _shown = controller;
    id<UIActionSheetDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(willPresentActionSheet:)]) [delegate willPresentActionSheet:self];
    [presenter presentViewController:controller animated:YES completion:nil];
    if ([delegate respondsToSelector:@selector(didPresentActionSheet:)]) [delegate didPresentActionSheet:self];
}

- (void)choseButtonAtIndex:(NSInteger)index {
    id<UIActionSheetDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(actionSheet:clickedButtonAtIndex:)]) [delegate actionSheet:self clickedButtonAtIndex:index];
    [self finishWithButtonIndex:index dismissing:NO animated:YES];
}

- (void)dismissWithClickedButtonIndex:(NSInteger)buttonIndex animated:(BOOL)animated {
    [self finishWithButtonIndex:buttonIndex dismissing:YES animated:animated];
}

- (void)finishWithButtonIndex:(NSInteger)index dismissing:(BOOL)dismissing animated:(BOOL)animated {
    UIAlertController *controller = _shown;
    if (!controller) return;
    id<UIActionSheetDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(actionSheet:willDismissWithButtonIndex:)]) [delegate actionSheet:self willDismissWithButtonIndex:index];
    _shown = nil;
    if (dismissing && controller.presentingViewController) [controller dismissViewControllerAnimated:animated completion:nil];
    if ([delegate respondsToSelector:@selector(actionSheet:didDismissWithButtonIndex:)]) [delegate actionSheet:self didDismissWithButtonIndex:index];
}

@end

#pragma clang diagnostic pop
