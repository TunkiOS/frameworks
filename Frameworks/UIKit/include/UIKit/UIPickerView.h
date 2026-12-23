#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIPickerViewDataSource, UIPickerViewDelegate;

/// A view of spinning columns of rows, one row selected in each column.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos)
NS_SWIFT_UI_ACTOR
@interface UIPickerView : UIView

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a picker view from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Gives the numbers of columns and rows.
@property (nullable, nonatomic, weak) id<UIPickerViewDataSource> dataSource;
/// Gives the rows' titles and sizes, and hears of selections.
@property (nullable, nonatomic, weak) id<UIPickerViewDelegate> delegate;
/// The number of columns, as the data source last gave it.
@property (nonatomic, readonly) NSInteger numberOfComponents;
/// The number of rows in a column, as the data source last gave it.
- (NSInteger)numberOfRowsInComponent:(NSInteger)component;
/// The size of a column's rows.
- (CGSize)rowSizeForComponent:(NSInteger)component;
/// The view showing a row; rows are drawn, not made of views, so this is nil.
- (nullable UIView *)viewForRow:(NSInteger)row forComponent:(NSInteger)component;
/// Asks the data source again for every count.
- (void)reloadAllComponents;
/// Asks the data source again for a column's rows.
- (void)reloadComponent:(NSInteger)component;
/// Selects a row in a column, without telling the delegate.
- (void)selectRow:(NSInteger)row inComponent:(NSInteger)component animated:(BOOL)animated;
/// The selected row of a column.
- (NSInteger)selectedRowInComponent:(NSInteger)component;
/// Whether a bar marks the selected rows; kept, as the selection is always drawn the same way.
@property (nonatomic) BOOL showsSelectionIndicator API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));

@end

/// Gives a picker view its numbers of columns and rows.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIPickerViewDataSource <NSObject>
@required
/// The number of columns.
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView;
/// The number of rows in a column.
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component;
@end

/// Describes a picker view's rows and hears of the user's selections.
API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIPickerViewDelegate <NSObject>
@optional
/// A column's width.
- (CGFloat)pickerView:(UIPickerView *)pickerView widthForComponent:(NSInteger)component API_UNAVAILABLE(tvos);
/// The height of a column's rows.
- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component API_UNAVAILABLE(tvos);
/// A row's title.
- (nullable NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component API_UNAVAILABLE(tvos);
/// A row's title with attributes, used over the plain title.
- (nullable NSAttributedString *)pickerView:(UIPickerView *)pickerView attributedTitleForRow:(NSInteger)row forComponent:(NSInteger)component API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(tvos);
/// A view for a row.
- (UIView *)pickerView:(UIPickerView *)pickerView viewForRow:(NSInteger)row forComponent:(NSInteger)component reusingView:(nullable UIView *)view API_UNAVAILABLE(tvos);
/// Called when the user selects a row.
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component API_UNAVAILABLE(tvos);
@end

NS_ASSUME_NONNULL_END
