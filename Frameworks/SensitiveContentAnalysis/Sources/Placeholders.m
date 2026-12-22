// Placeholder bodies for what SensitiveContentAnalysis declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SensitiveContentAnalysis/SensitiveContentAnalysis.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");
__asm__(".linker_option \"-framework\", \"VideoToolbox\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SensitiveContentAnalysis: %s is not implemented\n", name);
    abort();
}


@implementation SCSensitivityAnalysis
- (BOOL)isSensitive { Stop(__func__); }
- (NSSet<SCSensitiveContentType> *)detectedTypes { Stop(__func__); }
@end

@implementation SCSensitivityAnalyzer
- (nonnull instancetype)init { Stop(__func__); }
- (SCSensitivityAnalysisPolicy)analysisPolicy { Stop(__func__); }
- (void)analyzeImageFile:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)analyzeCGImage:(nonnull CGImageRef)image completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSProgress *)analyzeVideoFile:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(SCSensitivityAnalysis * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end
