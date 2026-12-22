#import <QuickLookUI/QuickLookUI.h>

#pragma clang diagnostic ignored "-Wunguarded-availability"

#define HIDDEN __attribute__((visibility("hidden")))

/// How a file is shown.
typedef NS_ENUM(NSInteger, QLPreviewKind) { QLPreviewKindIcon, QLPreviewKindImage, QLPreviewKindPDF, QLPreviewKindText, QLPreviewKindRichText };
extern HIDDEN QLPreviewKind QLPreviewKindForType(BOOL (^conforms)(NSString *type));

/// Which item a panel shows.
extern HIDDEN id QLSelectionCreate(void) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger QLSelectionGetIndex(id selection);
extern HIDDEN void QLSelectionSetIndex(id selection, NSInteger index, NSInteger count);
extern HIDDEN void QLSelectionReload(id selection, NSInteger count);
/// Whether there is an item for the index.
extern HIDDEN BOOL QLSelectionHasItem(id selection);
/// The index before or after the current one, or -1.
extern HIDDEN NSInteger QLSelectionStep(id selection, NSInteger step);

extern HIDDEN CGSize QLFittedSize(CGSize content, CGSize screen);

/// The title of an item: its own, or the name of its file.
extern HIDDEN NSString *QLTitleOfItem(id<QLPreviewItem> item);

@interface QLPreviewView ()
/// How large the picture or the page is that is shown, or zero.
- (NSSize)naturalSize;
@end
