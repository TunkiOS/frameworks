#if targetEnvironment(macCatalyst)
import Contacts
import CoreLocation
import Foundation
import Intents

// What only iOS and Mac Catalyst have. The expected values were recorded from Apple's Intents on macOS 27.0.

private func isSame(_ one: NSObject, _ other: Any?) -> Bool { one.isEqual(other) }

private func testMedia() throws {
    let item = INMediaItem(identifier: "1", title: "Song", type: .song, artwork: nil, artist: "Band")
    check(item.identifier == "1" && item.title == "Song" && item.type == .song && item.artwork == nil && item.artist == "Band", "item")
    check(INMediaItem(identifier: "1", title: "Song", type: .song, artwork: nil).artist == nil, "no artist")
    check(isSame(item, item.copy()) && isSame(item, INMediaItem(identifier: "1", title: "Song", type: .song, artwork: nil, artist: "Band")), "equal items")
    check(!isSame(item, INMediaItem(identifier: "2", title: "Song", type: .song, artwork: nil, artist: "Band")), "other items")
    let data = try NSKeyedArchiver.archivedData(withRootObject: item, requiringSecureCoding: true)
    check(isSame(item, try NSKeyedUnarchiver.unarchivedObject(ofClass: INMediaItem.self, from: data)), "archive")

    let search = INMediaSearch(__mediaType: .album, sortOrder: .newest, mediaName: "Name", artistName: nil, albumName: nil, genreNames: ["Rock"],
                               moodNames: nil, releaseDate: nil, reference: .currentlyPlaying, mediaIdentifier: "9")
    check(search.mediaType == .album && search.sortOrder == .newest && search.genreNames == ["Rock"] && search.reference == .currentlyPlaying, "search")

    let play = INPlayMediaIntent(__mediaItems: [item], mediaContainer: item, playShuffled: true, playbackRepeatMode: .all, resumePlayback: false,
                                 playbackQueueLocation: .later, playbackSpeed: 1.5, mediaSearch: search)
    check(play.mediaItems == [item] && play.mediaContainer == item && play.__playShuffled == true && play.playbackRepeatMode == .all, "play")
    check(play.__resumePlayback == false && play.playbackQueueLocation == .later && play.__playbackSpeed == 1.5 && play.mediaSearch?.mediaName == "Name", "how to play")
    let plain = INPlayMediaIntent(__mediaItems: nil, mediaContainer: nil, playShuffled: nil, playbackRepeatMode: .none, resumePlayback: nil)
    check(plain.playbackQueueLocation == .unknown && plain.mediaSearch == nil, "play without a place")
    check(INSearchForMediaIntent(mediaItems: [item], mediaSearch: search).mediaSearch?.mediaIdentifier == "9", "search intent")

    let response = INPlayMediaIntentResponse(code: .success, userActivity: nil)
    response.nowPlayingInfo = ["title": "Song"]
    check(response.code == .success && response.nowPlayingInfo?["title"] as? String == "Song", "response")
    // Apple's Swift interface has an enumeration of this name.
    let destinations: AnyObject = NSClassFromString("INMediaDestination")!
    let library = destinations.perform(NSSelectorFromString("libraryDestination")).takeUnretainedValue()
    let playlist = destinations.perform(NSSelectorFromString("playlistDestinationWithName:"), with: "Mine").takeUnretainedValue()
    check(library.value(forKey: "playlistName") == nil && playlist.value(forKey: "playlistName") as? String == "Mine", "destinations")
}

private func testCalls() {
    let person = INPerson(personHandle: INPersonHandle(value: "me@example.com", type: .emailAddress), nameComponents: nil, displayName: "Me",
                          image: nil, contactIdentifier: nil, customIdentifier: nil)
    check(INStartAudioCallIntent(destinationType: .emergency, contacts: [person]).destinationType == .emergency, "audio call")
    check(INStartVideoCallIntent(contacts: [person]).contacts == [person], "video call")
    check(INStartAudioCallIntentResponse(code: .ready, userActivity: nil).code == .ready, "response")
    let search = INSearchCallHistoryIntent(__dateCreated: nil, recipient: person, callCapabilities: .audioCall, callTypes: [.missed, .received], unseen: true)
    check(search.recipient == person && search.callCapabilities == .audioCall && search.callTypes == [.missed, .received] && search.__unseen == true, "history")
}

private func testRelevance() throws {
    let start = Date(timeIntervalSince1970: 100)
    let date = INDateRelevanceProvider(start: start, end: nil)
    check(date.startDate == start && date.endDate == nil && isSame(date, INDateRelevanceProvider(start: start, end: nil)), "date")
    let region = CLCircularRegion(center: CLLocationCoordinate2D(latitude: 1, longitude: 2), radius: 3, identifier: "here")
    check(INLocationRelevanceProvider(region: region).region.identifier == "here", "place")
    check(INDailyRoutineRelevanceProvider(situation: .work).situation == .work, "routine")

    let card = INDefaultCardTemplate(title: "Title")
    card.subtitle = "More"
    let cardCopy = card.copy() as! INDefaultCardTemplate
    check(cardCopy !== card && cardCopy.title == "Title" && cardCopy.subtitle == "More", "card")

    let shortcut = INRelevantShortcut(shortcut: INShortcut(userActivity: NSUserActivity(activityType: "com.example.test")))
    check(shortcut.relevanceProviders.isEmpty && shortcut.watchTemplate == nil && shortcut.shortcutRole == .action, "shortcut")
    shortcut.relevanceProviders = [date]
    shortcut.shortcutRole = .information
    let copy = shortcut.copy() as! INRelevantShortcut
    check(copy !== shortcut && copy.relevanceProviders.count == 1 && copy.shortcutRole == .information, "copied shortcut")

    // This would change what a Mac suggests.
    guard !Bundle(for: INIntent.self).bundlePath.hasPrefix("/System/") else { return }
    let isCalled = DispatchSemaphore(value: 0)
    INRelevantShortcutStore.default.setRelevantShortcuts([shortcut]) { error in
        check(error == nil, "store")
        isCalled.signal()
    }
    check(isCalled.wait(timeout: .now() + 60) == .success, "the block is called")
}

private func testTasks() throws {
    let created = DateComponents(year: 2026, month: 5)
    let task = INTask(title: INSpeakableString(spokenPhrase: "Milk"), status: .completed, taskType: .completable, spatialEventTrigger: nil,
                      temporalEventTrigger: nil, createdDateComponents: created, modifiedDateComponents: nil, identifier: "7", priority: .flagged)
    check(task.title.spokenPhrase == "Milk" && task.status == .completed && task.taskType == .completable && task.priority == .flagged, "task")
    check(task.createdDateComponents?.year == 2026 && task.modifiedDateComponents == nil && task.identifier == "7", "a task's times")
    check(task.spatialEventTrigger == nil && task.temporalEventTrigger == nil, "a task's triggers")
    let start = INDateComponentsRange(start: created, end: nil)
    let timed = INTemporalEventTrigger(dateComponentsRange: start)
    check(timed.dateComponentsRange.startDateComponents?.year == 2026, "a trigger's time")
    check(isSame(timed, timed.copy()) && isSame(timed, INTemporalEventTrigger(dateComponentsRange: start)), "equal times")
    let place = CLPlacemark(location: CLLocation(latitude: 1, longitude: 2), name: "Shop", postalAddress: nil)
    let placed = INSpatialEventTrigger(placemark: place, event: .depart)
    check(placed.event == .depart && placed.placemark.name == "Shop" && isSame(placed, placed.copy()), "a trigger's place")
    let both = INTask(title: INSpeakableString(spokenPhrase: "Milk"), status: .notCompleted, taskType: .completable, spatialEventTrigger: placed,
                      temporalEventTrigger: timed, createdDateComponents: nil, modifiedDateComponents: nil, identifier: nil, priority: .notFlagged)
    check(both.spatialEventTrigger?.event == .depart && isSame(timed, both.temporalEventTrigger), "a task with triggers")
    let plain = INTask(title: INSpeakableString(spokenPhrase: "Milk"), status: .notCompleted, taskType: .notCompletable, spatialEventTrigger: nil,
                       temporalEventTrigger: nil, createdDateComponents: nil, modifiedDateComponents: nil, identifier: nil)
    check(plain.priority == .unknown && plain.identifier == nil, "a task without a priority")
    check(isSame(task, task.copy()) && !isSame(task, plain), "equal tasks")
    let data = try NSKeyedArchiver.archivedData(withRootObject: task, requiringSecureCoding: true)
    check(isSame(task, try NSKeyedUnarchiver.unarchivedObject(ofClass: INTask.self, from: data)), "a task's archive")
}

func testMobile() throws {
    try testMedia()
    try testTasks()
    testCalls()
    try testRelevance()
}
#endif
