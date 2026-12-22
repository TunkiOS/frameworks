#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

/// What a person is to the user.
typedef NSString *INPersonRelationship __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// The user's father.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipFather __attribute__((swift_name("INPersonRelationship.father"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's mother.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipMother __attribute__((swift_name("INPersonRelationship.mother"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's parent.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipParent __attribute__((swift_name("INPersonRelationship.parent"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's brother.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipBrother __attribute__((swift_name("INPersonRelationship.brother"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's sister.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipSister __attribute__((swift_name("INPersonRelationship.sister"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's child.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipChild __attribute__((swift_name("INPersonRelationship.child"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's friend.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipFriend __attribute__((swift_name("INPersonRelationship.friend"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's spouse.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipSpouse __attribute__((swift_name("INPersonRelationship.spouse"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's partner.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipPartner __attribute__((swift_name("INPersonRelationship.partner"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's assistant.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipAssistant __attribute__((swift_name("INPersonRelationship.assistant"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's manager.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipManager __attribute__((swift_name("INPersonRelationship.manager"))) API_AVAILABLE(ios(10.2), watchos(3.2)) API_UNAVAILABLE(macos, tvos);
/// The user's son.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipSon __attribute__((swift_name("INPersonRelationship.son"))) API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.0)) API_UNAVAILABLE(tvos);
/// The user's daughter.
__attribute__((visibility("default"))) extern const INPersonRelationship INPersonRelationshipDaughter __attribute__((swift_name("INPersonRelationship.daughter"))) API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.0)) API_UNAVAILABLE(tvos);

#ifdef __cplusplus
}
#endif
