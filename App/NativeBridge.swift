import ActivityKit
import UIKit
import UserNotifications
import WebKit

/// Shows reminders as banners; timer alerts stay silent while the app is open (the page rings its own bell).
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if notification.request.identifier.hasPrefix("timer-") { completionHandler([]) }
        else { completionHandler([.banner, .sound]) }
    }
}

private func askPermission(_ then: @escaping (Bool) -> Void) {
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { ok, _ in then(ok) }
}

/// Training reminders for each upcoming program day (dated, so tests, rest days and minutes are exact).
final class ReminderBridge: NSObject, WKScriptMessageHandler {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any] else { return }
        let on = (d["on"] as? Bool) == true
        let items = d["dated"] as? [[String: Any]] ?? []
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(withIdentifiers: pending.map { $0.identifier }.filter { $0.hasPrefix("remind-") })
            guard on, !items.isEmpty else { return }
            askPermission { ok in
                guard ok else { return }
                for item in items {
                    guard let date = item["date"] as? String, let h = item["hour"] as? Int, let m = item["minute"] as? Int else { continue }
                    let parts = date.split(separator: "-").compactMap { Int($0) }
                    guard parts.count == 3 else { continue }
                    let content = UNMutableNotificationContent()
                    content.title = item["title"] as? String ?? "Rings"
                    content.body = item["body"] as? String ?? ""
                    content.sound = .default
                    var comps = DateComponents()
                    comps.year = parts[0]; comps.month = parts[1]; comps.day = parts[2]; comps.hour = h; comps.minute = m
                    let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    center.add(UNNotificationRequest(identifier: "remind-\(date)", content: content, trigger: trigger))
                }
            }
        }
    }
}

/// Rest and interval timers: an alert at every phase end (works when locked) plus a Live Activity countdown.
final class TimerBridge: NSObject, WKScriptMessageHandler {
    private var ids: [String] = []
    private var activity: Any?

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any], let action = d["action"] as? String else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
        ids = []
        if action == "clear" { endActivity(); return }

        let now = Date().timeIntervalSince1970
        let ends = d["ends"] as? [[String: Any]] ?? []
        askPermission { _ in }
        for (i, e) in ends.enumerated() {
            guard let at = e["at"] as? Double else { continue }
            let wait = at / 1000 - now
            guard wait > 0.5 else { continue }
            let content = UNMutableNotificationContent()
            content.title = e["title"] as? String ?? "Time"
            content.body = e["body"] as? String ?? ""
            content.sound = .default
            let id = "timer-\(Int(at))-\(i)"
            ids.append(id)
            center.add(UNNotificationRequest(identifier: id, content: content,
                                             trigger: UNTimeIntervalNotificationTrigger(timeInterval: wait, repeats: false)))
        }
        if let live = d["live"] as? [String: Any],
           let s = live["start"] as? Double, let e = live["end"] as? Double {
            let state = TimerAttributes.ContentState(title: live["title"] as? String ?? "Rest",
                                                     sub: live["sub"] as? String ?? "",
                                                     start: Date(timeIntervalSince1970: s / 1000),
                                                     end: Date(timeIntervalSince1970: e / 1000))
            startOrUpdate(state)
        }
    }

    private func startOrUpdate(_ state: TimerAttributes.ContentState) {
        guard #available(iOS 16.2, *), ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let content = ActivityContent(state: state, staleDate: state.end.addingTimeInterval(60))
        if let current = activity as? Activity<TimerAttributes>, current.activityState == .active {
            Task { await current.update(content) }
        } else {
            activity = try? Activity.request(attributes: TimerAttributes(name: "Rings"), content: content, pushType: nil)
        }
    }

    private func endActivity() {
        guard #available(iOS 16.2, *) else { return }
        for a in Activity<TimerAttributes>.activities {
            Task { await a.end(nil, dismissalPolicy: .immediate) }
        }
        activity = nil
    }
}

/// Saves a backup through the iOS share sheet (Files, AirDrop, Mail).
final class ShareBridge: NSObject, WKScriptMessageHandler {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let d = message.body as? [String: Any], let text = d["text"] as? String else { return }
        let name = d["name"] as? String ?? "Rings-backup.json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? text.data(using: .utf8)?.write(to: url)
        DispatchQueue.main.async {
            guard let root = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first?.rootViewController else { return }
            let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            vc.popoverPresentationController?.sourceView = root.view
            root.present(vc, animated: true)
        }
    }
}
