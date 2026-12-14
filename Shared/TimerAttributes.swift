import ActivityKit
import Foundation

/// Shared by the app and the Live Activity widget.
struct TimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var title: String
        var sub: String
        var start: Date
        var end: Date
    }
    var name: String
}
