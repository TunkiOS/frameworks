import Foundation
import PushKit

let registry = PKPushRegistry(queue: nil)
registry.desiredPushTypes = [PKPushType(rawValue: "PKPushTypeFileProvider")]
precondition(registry.desiredPushTypes?.count == 1)
precondition(registry.pushToken(forType: PKPushType(rawValue: "PKPushTypeFileProvider")) == nil)
let credentials = PKPushCredentials()
precondition(credentials.token.isEmpty)
let payload = PKPushPayload()
precondition(payload.dictionaryPayload.isEmpty)

if #available(macOS 26.4, iOS 26.4, macCatalyst 26.4, *) {
    precondition(!PKVoIPPushMetadata().mustReport)
}
