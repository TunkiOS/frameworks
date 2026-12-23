// A table cell's properties from before iOS 3, kept with the cell. Swift on Mac
// Catalyst does not see them, so they are written here: the text, font, colors
// and alignment are the title label's, the images the image view's, and the
// rest are kept for the caller. The target is not retained, as the system
// declares it.
#import <UIKit/UITableViewCellLabels.h>
#import <objc/runtime.h>

static char UITableViewCellHidesAccessoryKey, UITableViewCellTargetKey, UITableViewCellEditActionKey,
    UITableViewCellAccessoryActionKey;

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UITableViewCell (UITableViewCellDeprecatedLabels)

- (instancetype)initWithFrame:(CGRect)frame reuseIdentifier:(NSString *)reuseIdentifier {
    self = [self initWithStyle:UITableViewCellStyleDefault reuseIdentifier:reuseIdentifier];
    if (self) {
        self.frame = frame;
    }
    return self;
}

- (NSString *)text { return self.textLabel.text; }
- (void)setText:(NSString *)text { self.textLabel.text = text; [self setNeedsLayout]; }

- (UIFont *)font { return self.textLabel.font; }
- (void)setFont:(UIFont *)font { self.textLabel.font = font; [self setNeedsLayout]; }

- (NSTextAlignment)textAlignment { return self.textLabel.textAlignment; }
- (void)setTextAlignment:(NSTextAlignment)textAlignment { self.textLabel.textAlignment = textAlignment; }

- (NSLineBreakMode)lineBreakMode { return self.textLabel.lineBreakMode; }
- (void)setLineBreakMode:(NSLineBreakMode)lineBreakMode { self.textLabel.lineBreakMode = lineBreakMode; }

- (UIColor *)textColor { return self.textLabel.textColor; }
- (void)setTextColor:(UIColor *)textColor { self.textLabel.textColor = textColor; }

- (UIColor *)selectedTextColor { return self.textLabel.highlightedTextColor; }
- (void)setSelectedTextColor:(UIColor *)selectedTextColor { self.textLabel.highlightedTextColor = selectedTextColor; }

- (UIImage *)image { return self.imageView.image; }
- (void)setImage:(UIImage *)image { self.imageView.image = image; [self setNeedsLayout]; }

- (UIImage *)selectedImage { return self.imageView.highlightedImage; }
- (void)setSelectedImage:(UIImage *)selectedImage { self.imageView.highlightedImage = selectedImage; }

// Observed on Mac Catalyst 27.0: YES until set (checked by runTableCellLabelTests).
- (BOOL)hidesAccessoryWhenEditing {
    NSNumber *value = objc_getAssociatedObject(self, &UITableViewCellHidesAccessoryKey);
    return value ? value.boolValue : YES;
}
- (void)setHidesAccessoryWhenEditing:(BOOL)hides {
    objc_setAssociatedObject(self, &UITableViewCellHidesAccessoryKey, @(hides), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (id)target { return objc_getAssociatedObject(self, &UITableViewCellTargetKey); }
- (void)setTarget:(id)target {
    objc_setAssociatedObject(self, &UITableViewCellTargetKey, target, OBJC_ASSOCIATION_ASSIGN);
}

- (SEL)editAction {
    NSString *name = objc_getAssociatedObject(self, &UITableViewCellEditActionKey);
    return name ? NSSelectorFromString(name) : NULL;
}
- (void)setEditAction:(SEL)editAction {
    objc_setAssociatedObject(self, &UITableViewCellEditActionKey, editAction ? NSStringFromSelector(editAction) : nil,
                             OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (SEL)accessoryAction {
    NSString *name = objc_getAssociatedObject(self, &UITableViewCellAccessoryActionKey);
    return name ? NSSelectorFromString(name) : NULL;
}
- (void)setAccessoryAction:(SEL)accessoryAction {
    objc_setAssociatedObject(self, &UITableViewCellAccessoryActionKey, accessoryAction ? NSStringFromSelector(accessoryAction) : nil,
                             OBJC_ASSOCIATION_COPY_NONATOMIC);
}

@end

#pragma clang diagnostic pop
