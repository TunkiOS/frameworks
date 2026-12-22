#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Written in Objective-C because the class is generic, which a Swift
// implementation of an Objective-C class cannot be.

NS_ASSUME_NONNULL_BEGIN

/// The identifier of the candidate list item a text view offers.
NSTouchBarItemIdentifier const NSTouchBarItemIdentifierCandidateList = @"NSTouchBarItemIdentifierCandidateList";

@implementation NSCandidateListTouchBarItem {
    __weak NSView<NSTextInputClient> *_client;
    __weak id<NSCandidateListTouchBarItemDelegate> _delegate;
    BOOL _collapsed;
    BOOL _allowsCollapsing;
    BOOL _insertionPointVisible;
    BOOL _allowsTextInputContextCandidates;
    NSAttributedString *_Nonnull (^_Nullable _attributedStringForCandidate)(id, NSInteger);
    NSArray *_candidates;
    NSRange _selectedRange;
    NSString *_Nullable _originalString;
    NSString *_customizationLabel;
    NSView *_Nullable _view;
}

- (instancetype)initWithIdentifier:(NSTouchBarItemIdentifier)identifier {
    self = [super initWithIdentifier:identifier];
    if (self) [self takeDefaults];
    return self;
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self takeDefaults];
    return self;
}

/// QUIRK: on macOS 27.0.1 a new item allowed folding and the input
/// method's candidates, and reported its list as showing with no candidates
/// and no client; pinned by TouchBarItemTests.
- (void)takeDefaults {
    _allowsCollapsing = YES;
    _insertionPointVisible = YES;
    _allowsTextInputContextCandidates = YES;
    _candidates = @[];
    _selectedRange = NSMakeRange(NSNotFound, 0);
    _customizationLabel = @"";
}

/// The view the candidates are shown in, made the first time it is asked
/// for.
- (nullable NSView *)view {
    if (!_view) {
        _view = [[NSView alloc] initWithFrame:NSZeroRect];
        _view.hidden = !self.candidateListVisible;
    }
    return _view;
}

- (nullable NSView<NSTextInputClient> *)client { return _client; }
- (void)setClient:(nullable NSView<NSTextInputClient> *)client { _client = client; }

- (nullable id<NSCandidateListTouchBarItemDelegate>)delegate { return _delegate; }
- (void)setDelegate:(nullable id<NSCandidateListTouchBarItemDelegate>)delegate { _delegate = delegate; }

/// Runs a change that may show or hide the list, and tells the delegate
/// when it did.
- (void)changeVisibility:(void (^)(void))change {
    BOOL before = self.candidateListVisible;
    change();
    BOOL after = self.candidateListVisible;
    _view.hidden = !after;
    if (before != after && [_delegate respondsToSelector:@selector(candidateListTouchBarItem:changedCandidateListVisibility:)]) {
        [_delegate candidateListTouchBarItem:self changedCandidateListVisibility:after];
    }
}

- (BOOL)isCollapsed { return _collapsed; }

/// Folds the list away, unless folding is not allowed.
- (void)setCollapsed:(BOOL)collapsed {
    [self changeVisibility:^{ self->_collapsed = collapsed && self->_allowsCollapsing; }];
}

- (BOOL)allowsCollapsing { return _allowsCollapsing; }

/// Forbidding folding unfolds the list.
- (void)setAllowsCollapsing:(BOOL)allowsCollapsing {
    [self changeVisibility:^{
        self->_allowsCollapsing = allowsCollapsing;
        if (!allowsCollapsing) self->_collapsed = NO;
    }];
}

/// The list shows while it is not folded and the insertion point can be
/// seen.
- (BOOL)isCandidateListVisible { return !_collapsed && _insertionPointVisible; }

- (void)updateWithInsertionPointVisibility:(BOOL)isVisible {
    [self changeVisibility:^{ self->_insertionPointVisible = isVisible; }];
}

- (BOOL)allowsTextInputContextCandidates { return _allowsTextInputContextCandidates; }
- (void)setAllowsTextInputContextCandidates:(BOOL)allows { _allowsTextInputContextCandidates = allows; }

- (nullable NSAttributedString *_Nonnull (^)(id, NSInteger))attributedStringForCandidate { return _attributedStringForCandidate; }
- (void)setAttributedStringForCandidate:(nullable NSAttributedString *_Nonnull (^)(id, NSInteger))block { _attributedStringForCandidate = [block copy]; }

- (NSArray *)candidates { return _candidates; }

- (void)setCandidates:(NSArray *)candidates forSelectedRange:(NSRange)selectedRange inString:(nullable NSString *)originalString {
    _candidates = [candidates copy];
    _selectedRange = selectedRange;
    _originalString = [originalString copy];
}

- (NSString *)customizationLabel { return _customizationLabel; }

/// Nil sets the name back to empty.
- (void)setCustomizationLabel:(nullable NSString *)label { _customizationLabel = [label copy] ?: @""; }

@end

NS_ASSUME_NONNULL_END

#endif
