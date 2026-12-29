import SwiftUI

struct StopwatchView: View {
    struct Lap: Identifiable {
        let id = UUID()
        let number: Int
        let duration: TimeInterval
    }

    @State private var isRunning = false
    @State private var elapsed: TimeInterval = 0
    @State private var startDate: Date?
    @State private var lapStartElapsed: TimeInterval = 0
    @State private var laps: [Lap] = []

    private func elapsedTime(at date: Date) -> TimeInterval {
        guard isRunning, let startDate else { return elapsed }
        return elapsed + max(0, date.timeIntervalSince(startDate))
    }

    private var fastestDuration: TimeInterval? {
        laps.count >= 2 ? laps.map(\.duration).min() : nil
    }

    private var slowestDuration: TimeInterval? {
        laps.count >= 2 ? laps.map(\.duration).max() : nil
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer(minLength: 32)

                TimelineView(.animation(paused: !isRunning)) { context in
                    Text(formatTime(elapsedTime(at: context.date)))
                        .font(.system(size: 68, weight: .ultraLight))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 16)

                HStack {
                    Button(action: handleLapOrReset) {
                        Text(isRunning || elapsed == 0 ? "لفة" : "إعادة")
                            .font(.body.weight(.medium))
                            .frame(width: 84, height: 84)
                            .background(Color.secondary.opacity(0.25))
                            .foregroundStyle(elapsed == 0 && !isRunning ? .secondary : .primary)
                            .clipShape(Circle())
                    }
                    .disabled(elapsed == 0 && !isRunning)

                    Spacer()

                    Button(action: handleStartStop) {
                        Text(isRunning ? "إيقاف" : "بدء")
                            .font(.body.weight(.medium))
                            .frame(width: 84, height: 84)
                            .background(isRunning ? Color.red.opacity(0.25) : Color.green.opacity(0.25))
                            .foregroundStyle(isRunning ? .red : .green)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 24)

                List(laps.reversed()) { lap in
                    HStack {
                        Text("لفة \(lap.number)")
                        Spacer()
                        Text(formatTime(lap.duration))
                            .monospacedDigit()
                    }
                    .foregroundStyle(lapColor(for: lap))
                    .listRowBackground(Color.black)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(Color.black)
            .navigationTitle("ساعة الإيقاف")
        }
    }

    private func handleStartStop() {
        let now = Date()
        if isRunning {
            elapsed = elapsedTime(at: now)
            startDate = nil
            isRunning = false
        } else {
            startDate = now
            isRunning = true
        }
    }

    private func handleLapOrReset() {
        if isRunning {
            let total = elapsedTime(at: Date())
            let lapDuration = total - lapStartElapsed
            lapStartElapsed = total
            laps.append(Lap(number: laps.count + 1, duration: lapDuration))
        } else {
            elapsed = 0
            lapStartElapsed = 0
            startDate = nil
            laps.removeAll()
        }
    }

    private func lapColor(for lap: Lap) -> Color {
        guard let fastest = fastestDuration, let slowest = slowestDuration, fastest != slowest else {
            return .primary
        }
        if lap.duration == fastest { return .green }
        if lap.duration == slowest { return .red }
        return .primary
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let totalCS = Int(interval * 100)
        let cs = totalCS % 100
        let totalS = totalCS / 100
        let s = totalS % 60
        let m = totalS / 60
        return String(format: "%02d:%02d.%02d", m, s, cs)
    }
}
