// The constants ClassKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ClassKit/ClassKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const CLSContextTopic _Nonnull CLSContextTopicArtsAndMusic = @"ArtsAndMusic";
const CLSContextTopic _Nonnull CLSContextTopicComputerScienceAndEngineering = @"ComputerScienceAndEngineering";
const CLSContextTopic _Nonnull CLSContextTopicHealthAndFitness = @"HealthAndFitness";
const CLSContextTopic _Nonnull CLSContextTopicLiteracyAndWriting = @"LiteracyAndWriting";
const CLSContextTopic _Nonnull CLSContextTopicMath = @"Math";
const CLSContextTopic _Nonnull CLSContextTopicScience = @"Science";
const CLSContextTopic _Nonnull CLSContextTopicSocialScience = @"SocialScience";
const CLSContextTopic _Nonnull CLSContextTopicWorldLanguage = @"WorldLanguage";
NSString *const CLSErrorCodeDomain = @"com.apple.ClassKit";
const CLSErrorUserInfoKey CLSErrorObjectKey = @"CLSErrorObjectKey";
const CLSErrorUserInfoKey CLSErrorSuccessfulObjectsKey = @"CLSErrorSuccessfulObjectsKey";
const CLSErrorUserInfoKey CLSErrorUnderlyingErrorsKey = @"CLSErrorUnderlyingErrorsKey";
const CLSPredicateKeyPath CLSPredicateKeyPathDateCreated = @"dateCreated";
const CLSPredicateKeyPath CLSPredicateKeyPathIdentifier = @"identifier";
const CLSPredicateKeyPath CLSPredicateKeyPathParent = @"parent";
const CLSPredicateKeyPath CLSPredicateKeyPathTitle = @"title";
const CLSPredicateKeyPath CLSPredicateKeyPathTopic = @"topic";
const CLSPredicateKeyPath CLSPredicateKeyPathUniversalLinkURL = @"universalLinkURL";
