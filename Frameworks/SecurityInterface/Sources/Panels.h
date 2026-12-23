#import <Cocoa/Cocoa.h>
#import <SecurityInterface/SecurityInterface.h>

// What the panels that show certificates and identities keep.

__attribute__((visibility("hidden")))
@interface SIPanelValues : NSObject
@property (copy) NSArray *policies;
@property (copy) NSString *defaultButtonTitle, *alternateButtonTitle, *helpAnchor, *informativeText, *domain;
@property BOOL showsHelp;
@end

/// Tells a sheet's delegate on the main queue that it has ended: its selector takes the panel, the answer and the context.
extern __attribute__((visibility("hidden"))) void SIEndSheet(id panel, id delegate, SEL selector, void *context, NSInteger answer);
