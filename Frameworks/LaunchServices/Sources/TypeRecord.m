#import <LaunchServices/LaunchServices.h>
#import <LaunchServices/UTTypeRecord.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// The types that the system declares, as far as this framework has names for them.
static NSArray<NSString *> *SystemTypes(void) {
    return @[
        (id)kUTTypeItem, (id)kUTTypeContent, (id)kUTTypeCompositeContent, (id)kUTTypeMessage, (id)kUTTypeContact, (id)kUTTypeArchive,
        (id)kUTTypeDiskImage, (id)kUTTypeAliasRecord, (id)kUTTypeData, (id)kUTTypeDirectory, (id)kUTTypeResolvable, (id)kUTTypeSymLink,
        (id)kUTTypeExecutable, (id)kUTTypeMountPoint, (id)kUTTypeAliasFile, (id)kUTTypeURLBookmarkData, (id)kUTTypeURL, (id)kUTTypeFileURL,
        (id)kUTTypeText, (id)kUTTypePlainText, (id)kUTTypeUTF8PlainText, (id)kUTTypeUTF16ExternalPlainText, (id)kUTTypeUTF16PlainText,
        (id)kUTTypeDelimitedText, (id)kUTTypeCommaSeparatedText, (id)kUTTypeTabSeparatedText, (id)kUTTypeUTF8TabSeparatedText, (id)kUTTypeRTF,
        (id)kUTTypeHTML, (id)kUTTypeXML, (id)kUTTypeJavaSource, (id)kUTTypeSourceCode, (id)kUTTypeAssemblyLanguageSource, (id)kUTTypeCSource,
        (id)kUTTypeObjectiveCSource, (id)kUTTypeSwiftSource, (id)kUTTypeCPlusPlusSource, (id)kUTTypeObjectiveCPlusPlusSource, (id)kUTTypeCHeader,
        (id)kUTTypeCPlusPlusHeader, (id)kUTTypeScript, (id)kUTTypeAppleScript, (id)kUTTypeOSAScript, (id)kUTTypeOSAScriptBundle,
        (id)kUTTypeJavaScript, (id)kUTTypeShellScript, (id)kUTTypePerlScript, (id)kUTTypePythonScript, (id)kUTTypeRubyScript, (id)kUTTypePHPScript,
        (id)kUTTypeJSON, (id)kUTTypePropertyList, (id)kUTTypeXMLPropertyList, (id)kUTTypeBinaryPropertyList, (id)kUTTypeTXNTextAndMultimediaData,
        (id)kUTTypePDF, (id)kUTTypeRTFD, (id)kUTTypeFlatRTFD, (id)kUTTypeWebArchive, (id)kUTTypeJPEG2000, (id)kUTTypeQuickTimeImage, (id)kUTTypeImage,
        (id)kUTTypeJPEG, (id)kUTTypeTIFF, (id)kUTTypePICT, (id)kUTTypeGIF, (id)kUTTypePNG, (id)kUTTypeAppleICNS, (id)kUTTypeBMP, (id)kUTTypeICO,
        (id)kUTTypeRawImage, (id)kUTTypeScalableVectorGraphics, (id)kUTTypeLivePhoto, (id)kUTTypeAudiovisualContent, (id)kUTTypeMovie,
        (id)kUTTypeVideo, (id)kUTTypeAudio, (id)kUTTypeQuickTimeMovie, (id)kUTTypeMPEG, (id)kUTTypeMPEG2Video, (id)kUTTypeMPEG2TransportStream,
        (id)kUTTypeMP3, (id)kUTTypeMPEG4, (id)kUTTypeMPEG4Audio, (id)kUTTypeAppleProtectedMPEG4Audio, (id)kUTTypeAppleProtectedMPEG4Video,
        (id)kUTTypeAVIMovie, (id)kUTTypeAudioInterchangeFileFormat, (id)kUTTypeWaveformAudio, (id)kUTTypeMIDIAudio, (id)kUTTypePlaylist,
        (id)kUTTypeM3UPlaylist, (id)kUTTypeFolder, (id)kUTTypeVolume, (id)kUTTypePackage, (id)kUTTypeBundle, (id)kUTTypePluginBundle,
        (id)kUTTypeSpotlightImporter, (id)kUTTypeQuickLookGenerator, (id)kUTTypeXPCService, (id)kUTTypeFramework, (id)kUTTypeApplication,
        (id)kUTTypeApplicationBundle, (id)kUTTypeApplicationFile, (id)kUTTypeUnixExecutable, (id)kUTTypeJavaClass, (id)kUTTypeJavaArchive,
        (id)kUTTypeWindowsExecutable, (id)kUTTypeSystemPreferencesPane, (id)kUTTypeGNUZipArchive, (id)kUTTypeBzip2Archive, (id)kUTTypeZipArchive,
        (id)kUTTypeSpreadsheet, (id)kUTTypePresentation, (id)kUTTypeDatabase, (id)kUTTypeVCard, (id)kUTTypeToDoItem, (id)kUTTypeCalendarEvent,
        (id)kUTTypeEmailMessage, (id)kUTTypeInternetLocation, (id)kUTTypeInkText, (id)kUTTypeFont, (id)kUTTypeBookmark, (id)kUTType3DContent,
        (id)kUTTypePKCS12, (id)kUTTypeX509Certificate, (id)kUTTypeElectronicPublication, (id)kUTTypeLog,
    ];
}

/// The types that the program declares in its Info.plist.
static NSArray<NSString *> *ProgramTypes(void) {
    NSMutableArray<NSString *> *types = [NSMutableArray array];
    for (NSString *key in @[(__bridge NSString *)kUTExportedTypeDeclarationsKey, (__bridge NSString *)kUTImportedTypeDeclarationsKey]) {
        NSArray *declarations = [NSBundle.mainBundle objectForInfoDictionaryKey:key];
        if (![declarations isKindOfClass:NSArray.class]) continue;
        for (NSDictionary *declaration in declarations) {
            NSString *identifier = [declaration isKindOfClass:NSDictionary.class] ? declaration[@"UTTypeIdentifier"] : nil;
            if ([identifier isKindOfClass:NSString.class]) [types addObject:identifier];
        }
    }
    return types;
}

@implementation UTTypeRecord

// QUIRK: the case of an identifier doesn't matter, and the record has it as it was declared. Observed on macOS 27.0, and pinned by the
// public tests ("types").
+ (UTTypeRecord *)typeRecordWithIdentifier:(NSString *)identifier {
    static NSDictionary<NSString *, NSString *> *declared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableDictionary<NSString *, NSString *> *types = [NSMutableDictionary dictionary];
        for (NSString *type in [ProgramTypes() arrayByAddingObjectsFromArray:SystemTypes()]) types[type.lowercaseString] = type;
        declared = types;
    });
    NSString *wanted = identifier.lowercaseString, *type = wanted ? declared[wanted] : nil;
    if (!type && ![wanted hasPrefix:@"dyn."]) return nil;
    UTTypeRecord *record = [self new];
    record->_declared = type != nil;
    record->_identifier = type ?: [identifier copy];
    return record;
}

- (BOOL)isDynamic { return !_declared; }

- (BOOL)isEqual:(id)object { return [object isKindOfClass:UTTypeRecord.class] && [_identifier isEqual:((UTTypeRecord *)object)->_identifier]; }
- (NSUInteger)hash { return _identifier.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p> %@", self.class, self, _identifier]; }

@end
