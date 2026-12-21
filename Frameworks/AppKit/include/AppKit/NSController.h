#import <Foundation/Foundation.h>
#import <AppKit/NSKeyValueBinding.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The base of the controllers that sit between bound views and model
/// objects. It keeps track of the editors with pending edits and commits or
/// discards them on request.
@interface NSController : NSObject <NSCoding, NSEditor, NSEditorRegistration>

/// Makes a controller with no editors.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Registers an editor that has edits pending.
- (void)objectDidBeginEditing:(id<NSEditor>)editor;
/// Forgets an editor that no longer has edits pending.
- (void)objectDidEndEditing:(id<NSEditor>)editor;
/// Has every registered editor throw its edits away.
- (void)discardEditing;
/// Has every registered editor apply its edits; whether all of them did.
- (BOOL)commitEditing;
/// Commits the edits, then tells the delegate the outcome through the selector given.
- (void)commitEditingWithDelegate:(nullable id)delegate didCommitSelector:(nullable SEL)didCommitSelector contextInfo:(nullable void *)contextInfo;
/// Whether any editor has edits pending.
@property (readonly, getter=isEditing) BOOL editing;

@end

NS_ASSUME_NONNULL_END
