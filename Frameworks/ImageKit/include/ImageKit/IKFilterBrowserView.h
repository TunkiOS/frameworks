#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageKit/ImageKitBase.h>

@interface IKFilterBrowserView : NSView {
@private
    id _actionButton;
    id _addCollectionButton;
    id _browser;
    id _descriptionField;
    id _previewView;
    id _removeCollectionButton;
    id _searchField;
    id _OKButton;
    id _CancelButton;
    NSMutableArray *_foundFilters;
    NSDictionary *_options;
    BOOL _showPreviewView;
    BOOL _useNarrowLayout;
    id _modalDelegate;
    void *_priv[8];
}
- (void)setPreviewState:(BOOL)inState;
- (NSString *)filterName;
@end
