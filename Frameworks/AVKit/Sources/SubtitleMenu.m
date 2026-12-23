#import <AVKit/AVKit.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation AVLegibleMediaOptionsMenuController {
    AVPlayerItem *_item;
    AVMediaSelectionGroup *_group;
}

- (instancetype)initWithPlayer:(AVPlayer *)player {
    if ((self = [super init])) self.player = player;
    return self;
}

- (void)setPlayer:(AVPlayer *)player {
    _player = player;
    [self loadGroup];
}

/// Finds the subtitles of what plays now, which can take a while.
- (void)loadGroup {
    AVPlayerItem *item = _player.currentItem;
    if (item == _item) return;
    _item = item;
    [self setGroup:nil];
    __weak typeof(self) weakSelf = self;
    [item.asset loadMediaSelectionGroupForMediaCharacteristic:AVMediaCharacteristicLegible completionHandler:^(AVMediaSelectionGroup *group, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            typeof(self) strongSelf = weakSelf;
            if (strongSelf && strongSelf->_item == item) [strongSelf setGroup:group];
        });
    }];
}

- (void)setGroup:(AVMediaSelectionGroup *)group {
    BOOL before = _menuState.enabled;
    _group = group;
    _menuState.enabled = group.options.count > 0;
    id<AVLegibleMediaOptionsMenuControllerDelegate> delegate = _delegate;
    if (_menuState.enabled != before && [delegate respondsToSelector:@selector(legibleMenuController:didChangeMenuState:)])
        [delegate legibleMenuController:self didChangeMenuState:_menuState];
}

- (NSMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents {
    if (!(contents & AVLegibleMediaOptionsMenuContentsLegible)) return nil;
    [self loadGroup];
    AVMediaSelectionOption *selected = _group ? [_item.currentMediaSelection selectedMediaOptionInMediaSelectionGroup:_group] : nil;
    NSMenu *menu = [[NSMenu alloc] initWithTitle:@"Subtitles"];
    menu.autoenablesItems = NO;
    NSMenuItem *off = [menu addItemWithTitle:@"Off" action:@selector(choose:) keyEquivalent:@""];
    off.target = self;
    off.enabled = !_group || _group.allowsEmptySelection;
    off.state = selected ? NSControlStateValueOff : NSControlStateValueOn;
    if (_group.options.count) [menu addItem:NSMenuItem.separatorItem];
    for (AVMediaSelectionOption *option in _group.options) {
        NSMenuItem *entry = [menu addItemWithTitle:option.displayName action:@selector(choose:) keyEquivalent:@""];
        entry.target = self;
        entry.representedObject = option;
        entry.state = [option isEqual:selected] ? NSControlStateValueOn : NSControlStateValueOff;
    }
    return menu;
}

- (void)choose:(NSMenuItem *)entry {
    if (_group) [_item selectMediaOption:entry.representedObject inMediaSelectionGroup:_group];
    for (NSMenuItem *other in entry.menu.itemArray) other.state = other == entry ? NSControlStateValueOn : NSControlStateValueOff;
}

@end

#endif
