#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PhotosUI/PhotosUITypes.h>
#import <MapKit/MapKit.h>

@class PHCloudIdentifier;
@class PHProjectSection;
@class PHProjectSectionContent;
@class PHProjectElement;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) PHProjectCreationSource : NSInteger;
typedef enum PHProjectCreationSource PHProjectCreationSource API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);

enum API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) __attribute__((swift_name("PHProjectInfo.CreationSource"))) PHProjectCreationSource : NSInteger {
    PHProjectCreationSourceUndefined API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 0,
    PHProjectCreationSourceUserSelection API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 1,
    PHProjectCreationSourceAlbum API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 2,
    PHProjectCreationSourceMemory API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 3,
    PHProjectCreationSourceMoment API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 4,
    PHProjectCreationSourceProject API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 20,
    PHProjectCreationSourceProjectBook API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 21,
    PHProjectCreationSourceProjectCalendar API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 22,
    PHProjectCreationSourceProjectCard API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 23,
    PHProjectCreationSourceProjectPrintOrder API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 24,
    PHProjectCreationSourceProjectSlideshow API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 25,
    PHProjectCreationSourceProjectExtension API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 26
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectInfo : NSObject <NSSecureCoding>
@property (readonly, nonatomic) PHProjectCreationSource creationSource;
@property (readonly, nonatomic) PHProjectType _Nonnull projectType;
@property (readonly, nonatomic) NSArray<PHProjectSection *> * _Nonnull sections;
@property (readonly, nonatomic) BOOL brandingEnabled API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@property (readonly, nonatomic) BOOL pageNumbersEnabled API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@property (readonly, nonatomic, nullable) NSString *productIdentifier API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@property (readonly, nonatomic, nullable) NSString *themeIdentifier API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) PHProjectSectionType : NSInteger;
typedef enum PHProjectSectionType PHProjectSectionType API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);

enum API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) __attribute__((swift_name("PHProjectSection.SectionType"))) PHProjectSectionType : NSInteger {
    PHProjectSectionTypeUndefined API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 0,
    PHProjectSectionTypeCover API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 1,
    PHProjectSectionTypeContent API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 2,
    PHProjectSectionTypeAuxiliary API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectSection : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSArray<PHProjectSectionContent *> * _Nonnull sectionContents;
@property (readonly, nonatomic) PHProjectSectionType sectionType;
@property (readonly, nonatomic) NSString * _Nonnull title;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectSectionContent : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSArray<__kindof PHProjectElement *> * _Nonnull elements;
@property (readonly, nonatomic) NSInteger numberOfColumns;
@property (readonly, nonatomic) double aspectRatio;
@property (readonly, nonatomic) NSArray<PHCloudIdentifier *> * _Nonnull cloudAssetIdentifiers;
@property (readonly, nonatomic, nullable) NSColor *backgroundColor API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectElement : NSObject <NSSecureCoding>
@property (readonly, nonatomic) double weight;
@property (readonly, nonatomic) CGRect placement;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

typedef NSString *PHProjectRegionOfInterestIdentifier __attribute__((swift_name("PHProjectRegionOfInterest.Identifier"))) __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectRegionOfInterest : NSObject <NSSecureCoding>
@property (readonly, nonatomic) CGRect rect;
@property (readonly, nonatomic) double weight;
@property (readonly, nonatomic) double quality API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@property (readonly, nonatomic) PHProjectRegionOfInterestIdentifier _Nonnull identifier;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectAssetElement : PHProjectElement <NSSecureCoding>
@property (readonly, nonatomic) PHCloudIdentifier * _Nonnull cloudAssetIdentifier;
@property (readonly, nonatomic) NSString * _Nonnull annotation;
@property (readonly, nonatomic) CGRect cropRect;
@property (readonly, nonatomic) NSArray<PHProjectRegionOfInterest *> * _Nonnull regionsOfInterest;
@property (readonly, nonatomic) BOOL horizontallyFlipped API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@property (readonly, nonatomic) BOOL verticallyFlipped API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, macCatalyst, tvos);
@end

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) PHProjectTextElementType : NSInteger;
typedef enum PHProjectTextElementType PHProjectTextElementType API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst);

enum API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) __attribute__((swift_name("PHProjectTextElement.ElementType"))) PHProjectTextElementType : NSInteger {
    PHProjectTextElementTypeBody API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst) = 0,
    PHProjectTextElementTypeTitle API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst),
    PHProjectTextElementTypeSubtitle API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectTextElement : PHProjectElement <NSSecureCoding>
@property (readonly, nonatomic) NSString * _Nonnull text;
@property (readonly, nonatomic, nullable) NSAttributedString *attributedText;
@property (readonly) PHProjectTextElementType textElementType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectJournalEntryElement : PHProjectElement <NSSecureCoding>
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic, nullable) PHProjectAssetElement *assetElement;
@property (readonly, nonatomic, nullable) PHProjectTextElement *textElement;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, macCatalyst)
@interface PHProjectMapElement : PHProjectElement <NSSecureCoding>
@property (readonly, nonatomic) MKMapType mapType;
@property (readonly, nonatomic) CLLocationCoordinate2D centerCoordinate;
@property (readonly, nonatomic) CLLocationDirection heading;
@property (readonly, nonatomic) CGFloat pitch;
@property (readonly, nonatomic) CLLocationDistance altitude;
@property (readonly, copy, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull annotations;
@end

#ifdef __cplusplus
}
#endif
