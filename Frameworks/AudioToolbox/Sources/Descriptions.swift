import AudioToolboxPrivate
import Foundation

/// Some lines on one of the objects here, for whoever looks for a mistake.
private func describe(_ object: UnsafeMutableRawPointer) -> String {
    let any = Unmanaged<AnyObject>.fromOpaque(object).takeUnretainedValue()
    var lines: [String] = []
    switch any {
    case let graph as GraphObject:
        lines.append("AudioUnitGraph \(object): \(graph.isOpen ? "open" : "closed"), \(graph.isInitialized ? "" : "not ")initialized, \(graph.isRunning ? "" : "not ")running")
        for id in graph.nodeIDs {
            guard let description = try? graph.info(id).0 else { lines.append("  node \(id): a graph"); continue }
            lines.append("  node \(id): \(text(of: description.componentType)) \(text(of: description.componentSubType)) \(text(of: description.componentManufacturer))")
        }
        for link in graph.links {
            if case .output(let end) = link.source {
                lines.append("  node \(end.node) bus \(end.bus) => node \(link.input.node) bus \(link.input.bus)")
            } else { lines.append("  callback => node \(link.input.node) bus \(link.input.bus)") }
        }
    case let sequence as SequenceObject:
        lines.append("MusicSequence \(object): \(sequence.tracks.count) tracks")
        for (index, track) in ([sequence.tempoTrack] + sequence.tracks).enumerated() {
            lines.append("  \(index == 0 ? "tempo track" : "track \(index - 1)"): \(track.track.entries.count) events, \(track.track.length) beats")
        }
    case let track as TrackObject:
        lines.append("MusicTrack \(object): \(track.track.length) beats")
        for event in track.track.entries { lines.append("  \(event.beat): type \(event.type), \(event.bytes.count) bytes") }
    default: lines.append("\(type(of: any)) \(object)")
    }
    return lines.joined(separator: "\n") + "\n"
}
@_cdecl("CAShowFile") public func show(_ object: UnsafeMutableRawPointer, _ file: UnsafeMutablePointer<FILE>) { fputs(describe(object), file) }
@_cdecl("CAShow") public func show(_ object: UnsafeMutableRawPointer) { show(object, stdout) }
