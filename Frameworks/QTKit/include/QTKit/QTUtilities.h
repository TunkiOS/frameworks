#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The four characters of a code.
QTKIT_EXTERN NSString *QTStringForOSType(OSType type);
/// The code a text's first four characters spell.
QTKIT_EXTERN OSType QTOSTypeForString(NSString * _Nullable string);

NS_ASSUME_NONNULL_END
