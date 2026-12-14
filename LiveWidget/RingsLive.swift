import ActivityKit
import SwiftUI
import WidgetKit

private let gold = Color(red: 0.886, green: 0.761, blue: 0.478)
private let goldLight = Color(red: 0.945, green: 0.875, blue: 0.682)
private let lapis = Color(red: 0.078, green: 0.137, blue: 0.341)

@main
struct RingsLiveBundle: WidgetBundle {
    var body: some Widget { RingsTimerActivity() }
}

struct RingsTimerActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerAttributes.self) { context in
            LockScreenView(state: context.state)
                .activityBackgroundTint(lapis)
                .activitySystemActionForegroundColor(gold)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "star.fill").foregroundColor(gold).font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: context.state.start...context.state.end, countsDown: true)
                        .monospacedDigit().font(.system(.title, design: .serif).weight(.semibold))
                        .foregroundColor(goldLight).multilineTextAlignment(.trailing).frame(maxWidth: 110)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.state.title).font(.system(.headline, design: .serif)).foregroundColor(.white)
                        if !context.state.sub.isEmpty {
                            Text(context.state.sub).font(.caption).foregroundColor(gold).lineLimit(1)
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            } compactLeading: {
                Image(systemName: "star.fill").foregroundColor(gold)
            } compactTrailing: {
                Text(timerInterval: context.state.start...context.state.end, countsDown: true)
                    .monospacedDigit().foregroundColor(goldLight).frame(maxWidth: 52)
            } minimal: {
                Image(systemName: "star.fill").foregroundColor(gold)
            }
        }
    }
}

struct LockScreenView: View {
    let state: TimerAttributes.ContentState
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Image(systemName: "star.fill").foregroundColor(gold).font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title).font(.system(.title3, design: .serif).weight(.semibold)).foregroundColor(.white)
                    if !state.sub.isEmpty {
                        Text(state.sub).font(.footnote).foregroundColor(gold).lineLimit(1)
                    }
                }
                Spacer()
                Text(timerInterval: state.start...state.end, countsDown: true)
                    .monospacedDigit().font(.system(size: 40, weight: .semibold, design: .serif))
                    .foregroundColor(goldLight).multilineTextAlignment(.trailing).frame(maxWidth: 140)
            }
            ProgressView(timerInterval: state.start...state.end, countsDown: true) { EmptyView() } currentValueLabel: { EmptyView() }
                .tint(gold)
        }
        .padding(16)
    }
}
