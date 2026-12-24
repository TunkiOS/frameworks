#import <AVKit/AVKit.h>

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

/// What is chosen of the subtitles that there are now.
- (AVMediaSelectionOption *)selectedOption {
    [self loadGroup];
    return _group ? [_item.currentMediaSelection selectedMediaOptionInMediaSelectionGroup:_group] : nil;
}

#if TARGET_OS_OSX
- (NSMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents {
    if (!(contents & AVLegibleMediaOptionsMenuContentsLegible)) return nil;
    AVMediaSelectionOption *selected = [self selectedOption];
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
#else
- (UIMenu *)menuWithContents:(AVLegibleMediaOptionsMenuContents)contents {
    if (!(contents & AVLegibleMediaOptionsMenuContentsLegible)) return nil;
    AVMediaSelectionOption *selected = [self selectedOption];
    UIAction *off = [self actionForOption:nil title:@"Off" chosen:!selected];
    if (_group && !_group.allowsEmptySelection) off.attributes = UIMenuElementAttributesDisabled;
    NSMutableArray<UIMenuElement *> *entries = [NSMutableArray array];
    for (AVMediaSelectionOption *option in _group.options)
        [entries addObject:[self actionForOption:option title:option.displayName chosen:[option isEqual:selected]]];
    NSArray<UIMenuElement *> *children = @[off];
    if (entries.count) children = @[off, [UIMenu menuWithTitle:@"" image:nil identifier:nil options:UIMenuOptionsDisplayInline children:entries]];
    return [UIMenu menuWithTitle:@"Subtitles" children:children];
}

- (UIAction *)actionForOption:(AVMediaSelectionOption *)option title:(NSString *)title chosen:(BOOL)chosen {
    AVPlayerItem *item = _item;
    AVMediaSelectionGroup *group = _group;
    UIAction *action = [UIAction actionWithTitle:title image:nil identifier:nil handler:^(UIAction *sender) {
        if (group) [item selectMediaOption:option inMediaSelectionGroup:group];
    }];
    action.state = chosen ? UIMenuElementStateOn : UIMenuElementStateOff;
    return action;
}
#endif

@end
