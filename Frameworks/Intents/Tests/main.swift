import CoreLocation
import Foundation
import Intents

// Intents and their values, against a build of this framework.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

func archived<T: NSObject & NSSecureCoding>(_ object: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
}

/// What a call answers in the background.
func answer<T>(_ call: (@escaping (T) -> Void) -> Void) -> T {
    let done = DispatchSemaphore(value: 0)
    var result: T?
    call { result = $0; done.signal() }
    check(done.wait(timeout: .now() + 20) == .success, "an answer")
    return result!
}

func people() {
    let handle = INPersonHandle(value: "x@y", type: .emailAddress)
    check(handle.label == nil && handle == INPersonHandle(value: "x@y", type: .emailAddress) && archived(handle) == handle, "a handle")
    func person(_ handle: INPersonHandle?, _ components: PersonNameComponents?, _ name: String?) -> INPerson {
        INPerson(personHandle: handle ?? INPersonHandle(value: nil, type: .unknown), nameComponents: components, displayName: name, image: nil, contactIdentifier: "c", customIdentifier: "k")
    }
    var name = PersonNameComponents()
    name.givenName = "Al"
    name.familyName = "Bo"
    check(person(handle, nil, nil).displayName == "x@y" && person(handle, name, nil).displayName == "Al Bo", "a name in place of another")
    let known = person(handle, name, "D")
    check(known.displayName == "D" && person(nil, nil, nil).displayName == "" && !known.isMe && !known.isContactSuggestion, "a name")
    check(known.vocabularyIdentifier == "k" && known.spokenPhrase == "D" && known.pronunciationHint == "D" && known.aliases == nil, "what is said")
    check(archived(known) == known && known != person(handle, name, "E"), "an archived person")
    let record = INCallRecord(__identifier: "i", dateCreated: nil, callRecordType: .missed, callCapability: .audioCall, callDuration: 2, unseen: true,
                              participants: [known], numberOfCalls: 3, isCallerIdBlocked: nil)
    check(record.participants == [known] && record.callRecordType == .missed && archived(record) == record, "a call")
}

/// Stands for an address of Contacts, which would load the system's Intents.
final class Address: NSObject, NSCopying {
    @objc let street = "", city = "Town", state = "", postalCode = "", country = ""
    func copy(with zone: NSZone?) -> Any { self }
}

/// Without Contacts, Swift doesn't see the method that makes these.
func placemark(_ name: String?, _ address: Address?) -> CLPlacemark {
    typealias Function = @convention(c) (AnyClass, Selector, CLLocation, NSString?, Address?) -> Unmanaged<CLPlacemark>
    let selector = NSSelectorFromString("placemarkWithLocation:name:postalAddress:")
    let function = unsafeBitCast(method_getImplementation(class_getClassMethod(CLPlacemark.self, selector)!), to: Function.self)
    return function(CLPlacemark.self, selector, CLLocation(latitude: 1, longitude: 2), name as NSString?, address).takeUnretainedValue()
}

func items() {
    let phrase = INSpeakableString(spokenPhrase: "hi")
    check(phrase.vocabularyIdentifier == "hi" && phrase.pronunciationHint == nil && archived(phrase) == phrase, "a phrase")
    let object = INObject(identifier: "i", display: "d")
    check(object.spokenPhrase == "d" && object.vocabularyIdentifier == "i" && archived(object) == object, "an object")
    let copy = object.copy() as! INObject
    copy.subtitleString = "s"
    check(object.subtitleString == nil && copy != object, "a copy of its own")
    let collection = INObjectCollection(sections: [INObjectSection(title: "t", items: [object]), INObjectSection(title: nil, items: [copy])])
    check(collection.allItems == [object, copy] && INObjectCollection(items: [object]).sections.count == 1, "a collection")
    let image = INImage(imageData: Data([1]))
    check(image == INImage(imageData: Data([1])) && image != INImage(named: "a") && archived(image) == image, "images")

    let file = INFile(data: Data("abc".utf8), filename: "a.txt", typeIdentifier: nil)
    check(file.data.count == 3 && file.typeIdentifier == nil && file.fileURL == nil && !file.removedOnCompletion && archived(file) == file, "a file")
    let hosts = INFile(fileURL: URL(fileURLWithPath: "/etc/hosts"), filename: nil, typeIdentifier: nil)
    check(hosts.filename == "hosts" && !hosts.data.isEmpty && INPaymentMethod.applePay().type == .applePay, "a file on the disk")

    let place = placemark("N", nil)
    check(place.name == "N" && place.location?.coordinate.longitude == 2 && place.locality == nil, "a place")
    let home = placemark(nil, Address())
    check(home.locality == "Town" && home.postalCode == nil && home != place, "a place with an address")
    let seat = INSeat(seatSection: "A", seatRow: "1", seatNumber: "2", seatingType: nil)
    let trip = INBoatTrip(provider: "P", boatName: "B", boatNumber: nil, tripDuration: INDateComponentsRange(start: DateComponents(day: 1), end: nil),
                          departureBoatTerminalLocation: place, arrivalBoatTerminalLocation: place)
    let boat = INBoatReservation(itemReference: phrase, reservationNumber: "7", bookingTime: Date(timeIntervalSince1970: 0), reservationStatus: .confirmed,
                                 reservationHolderName: "H", actions: nil, url: nil, reservedSeat: seat, boatTrip: trip)
    check(boat.reservationNumber == "7" && boat.reservationStatus == .confirmed && boat.reservedSeat == seat && archived(boat) == boat, "a reservation")
}

/// An intent as Xcode writes it, and its response.
@objc(OrderIntent) final class OrderIntent: INIntent {
    override class var supportsSecureCoding: Bool { true }
    @NSManaged var item: String?
    @NSManaged var count: NSNumber?
    @NSManaged var size: Int
    @NSManaged var isHot: Bool
    @NSManaged var weight: Double
}
@objc(OrderIntentResponse) final class OrderIntentResponse: INIntentResponse {
    override class var supportsSecureCoding: Bool { true }
    @objc private(set) var code = 0
    @NSManaged var reply: String?
    convenience init(code: Int) {
        self.init()
        self.code = code
    }
}

func intents() {
    let intent = OrderIntent()
    check(intent.item == nil && intent.size == 0 && !intent.isHot, "a new intent")
    intent.item = "tea"
    intent.count = 2
    intent.size = 3
    intent.isHot = true
    intent.weight = 1.5
    check(intent.item == "tea" && intent.count == 2 && intent.size == 3 && intent.isHot && intent.weight == 1.5, "its values")
    check(intent.value(forKey: "item") as? String == "tea", "a value by its key")
    let copy = intent.copy() as! OrderIntent
    check(copy == intent && copy.weight == 1.5 && archived(intent) == intent, "copies")
    copy.item = "milk"
    check(intent.item == "tea" && copy != intent, "a copy of its own")
    intent.__setImage(INImage(named: "a"), forParameterNamed: "item")
    check(intent.__image(forParameterNamed: "item") == INImage(named: "a") && intent.__image(forParameterNamed: "count") == nil, "an image")
    check(!intent.responds(to: NSSelectorFromString("other")), "nothing else")

    func status(_ response: INIntentResponse?) -> Int { INInteraction(intent: intent, response: response).intentHandlingStatus.rawValue }
    let done = OrderIntentResponse(code: 4)
    done.reply = "ok"
    let interaction = INInteraction(intent: intent, response: done)
    check((interaction.intentResponse as! OrderIntentResponse).code == 4 && (interaction.intentResponse as! OrderIntentResponse).reply == "ok", "a response")
    check(interaction.intentHandlingStatus == .success && status(OrderIntentResponse(code: 2)) == 5 && status(nil) == 0, "how it went")
    check(status(INSendMessageIntentResponse(code: .failureRequiringAppLaunch, userActivity: nil)) == 5, "the app is needed")
    check(status(INAnswerCallIntentResponse(code: .success, userActivity: nil)) == 3, "a call was answered")
    check(interaction.direction == .unspecified && interaction.dateInterval?.duration == 0 && !interaction.identifier.isEmpty, "an interaction")
    check(answer { done in interaction.donate { done($0 == nil) } } && answer { done in INInteraction.deleteAll { done($0 == nil) } }, "donations")
}

func messages() {
    let person = INPerson(personHandle: INPersonHandle(value: "5", type: .phoneNumber), nameComponents: nil, displayName: "D", image: nil, contactIdentifier: nil, customIdentifier: nil)
    let intent = INSendMessageIntent(recipients: [person], outgoingMessageType: .outgoingMessageText, content: "c", speakableGroupName: INSpeakableString(spokenPhrase: "g"),
                                     conversationIdentifier: "i", serviceName: "s", sender: nil, attachments: nil)
    check(intent.recipients == [person] && intent.content == "c" && intent.outgoingMessageType == .outgoingMessageText && archived(intent) == intent, "a message")
    let metadata = INSendMessageIntentDonationMetadata()
    metadata.recipientCount = 2
    metadata.isReplyToCurrentUser = true
    intent.donationMetadata = metadata
    check((intent.donationMetadata as? INSendMessageIntentDonationMetadata)?.recipientCount == 2, "its metadata")

    let result = INPersonResolutionResult.success(with: person), text = "\(INSendMessageRecipientResolutionResult(personResolutionResult: result))"
    check(text.contains("INSendMessageRecipientResolutionResult") && text.contains("displayName") == "\(result)".contains("displayName"), "a result")
    check(INStringResolutionResult.needsValue() != INStringResolutionResult.needsValue(), "results aren't compared")
    check("\(INSendMessageRecipientResolutionResult.unsupported(forReason: .offline))".contains("reason = 2"), "a reason")
}

func shortcuts() {
    let intent = OrderIntent()
    check(INShortcut(intent: intent)?.intent == intent && INShortcut(userActivity: NSUserActivity(activityType: "a.b")).intent == nil, "shortcuts")
    check(INExtension().handler(for: intent) == nil, "nothing handles it")
    check(answer { done in INVoiceShortcutCenter.shared.getAllVoiceShortcuts { all, error in done(all?.isEmpty == true && error == nil) } }, "no shortcuts")
    check(INFocusStatusCenter.default.authorizationStatus == .restricted && INFocusStatusCenter.default.focusStatus.__isFocused == nil, "no focus")
}

func additions() {
    let activity = NSUserActivity(activityType: "a.b")
    activity.suggestedInvocationPhrase = "say"
    check(activity.suggestedInvocationPhrase == "say" && activity.interaction == nil, "an activity")
    let text = withVaList(["b" as NSString]) { NSString.__deferredLocalizedIntentsString(withFormat: "a %@ %d", fromTable: nil, arguments: $0) }
    check("\(text)" == "a b %d", "a text for later")
}

#if targetEnvironment(macCatalyst)
try testMobile()
print("The tests of iOS's intents passed")
#endif
for test in [people, items, intents, messages, shortcuts, additions] { test() }
print("Intents tests passed")
