#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) InstallerSectionDirection : NSInteger;
typedef enum InstallerSectionDirection InstallerSectionDirection;

enum InstallerSectionDirection : NSInteger {
    InstallerDirectionForward = 0,
    InstallerDirectionBackward,
    InstallerDirectionUndefined
};
@class InstallerSection;
struct InstallerPane_Private;
typedef struct InstallerPane_Private InstallerPane_Private;

@interface InstallerPane : NSObject {
@private
    NSView *_contentView;
    NSView *_initialKeyView;
    NSView *_firstKeyView;
    NSView *_lastKeyView;
    InstallerPane *_nextPane;
    id parentSection;
    InstallerPane_Private *_private;
}
@property (retain, nonatomic) NSView *contentView;
@property (retain, nonatomic) NSView *initialKeyView;
@property (retain, nonatomic) NSView *firstKeyView;
@property (retain, nonatomic) NSView *lastKeyView;
@property (retain, nonatomic) InstallerPane *nextPane;
- (instancetype)initWithSection:(id)parent;
@property (readonly, atomic, strong) NSString *title;
@property (readonly, atomic, strong) InstallerSection *section;
- (void)willEnterPane:(InstallerSectionDirection)dir;
- (void)didEnterPane:(InstallerSectionDirection)dir;
- (BOOL)shouldExitPane:(InstallerSectionDirection)dir;
- (void)willExitPane:(InstallerSectionDirection)dir;
- (void)didExitPane:(InstallerSectionDirection)dir;
@property (atomic) BOOL nextEnabled;
@property (atomic) BOOL previousEnabled;
@property (readonly, atomic) BOOL gotoNextPane;
@property (readonly, atomic) BOOL gotoPreviousPane;
@end

#ifdef __cplusplus
}
#endif
