import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .alarm

    enum Tab: Hashable {
        case worldClock, alarm, stopwatch, timer
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            WorldClockView()
                .tabItem {
                    Label("العالمية", systemImage: "globe")
                }
                .tag(Tab.worldClock)

            AlarmListView()
                .tabItem {
                    Label("المنبه", systemImage: "alarm.fill")
                }
                .tag(Tab.alarm)

            StopwatchView()
                .tabItem {
                    Label("ساعة الإيقاف", systemImage: "stopwatch.fill")
                }
                .tag(Tab.stopwatch)

            TimerView()
                .tabItem {
                    Label("المؤقت", systemImage: "timer")
                }
                .tag(Tab.timer)
        }
        .tint(.orange)
    }
}

#Preview {
    ContentView()
        .environmentObject(AlarmStore())
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
