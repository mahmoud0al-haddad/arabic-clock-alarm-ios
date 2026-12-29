import SwiftUI

struct TimerView: View {
    @State private var selectedHours = 0
    @State private var selectedMinutes = 5
    @State private var selectedSeconds = 0

    @State private var totalDuration: TimeInterval = 0
    @State private var remaining: TimeInterval = 0
    @State private var endDate: Date?
    @State private var isRunning = false
    @State private var isPaused = false

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    private var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return min(1, max(0, remaining / totalDuration))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                if !isRunning && !isPaused {
                    HStack(spacing: 0) {
                        pickerColumn(title: "ساعات", range: 0..<24, selection: $selectedHours)
                        pickerColumn(title: "دقائق", range: 0..<60, selection: $selectedMinutes)
                        pickerColumn(title: "ثوانٍ", range: 0..<60, selection: $selectedSeconds)
                    }
                    .frame(height: 220)
                    .padding(.horizontal)
                } else {
                    ZStack {
                        Circle()
                            .stroke(Color.secondary.opacity(0.25), lineWidth: 9)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Color.orange, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.1), value: progress)

                        VStack(spacing: 10) {
                            Text(formatRemaining(remaining))
                                .font(.system(size: 54, weight: .ultraLight))
                                .monospacedDigit()
                            if let endDate {
                                Label(endDate.formatted(date: .omitted, time: .shortened), systemImage: "bell.fill")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(width: 260, height: 260)
                    .padding(.top, 12)
                }

                HStack {
                    Button(action: cancelTimer) {
                        Text("إلغاء")
                            .font(.body.weight(.medium))
                            .frame(width: 84, height: 84)
                            .background(Color.secondary.opacity(0.25))
                            .foregroundStyle(isRunning || isPaused ? .primary : .secondary)
                            .clipShape(Circle())
                    }
                    .disabled(!isRunning && !isPaused)

                    Spacer()

                    Button(action: primaryAction) {
                        Text(primaryButtonTitle)
                            .font(.body.weight(.medium))
                            .frame(width: 84, height: 84)
                            .background(isRunning ? Color.orange.opacity(0.25) : Color.green.opacity(0.25))
                            .foregroundStyle(isRunning ? .orange : .green)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 28)

                Spacer()
            }
            .padding(.top, 24)
            .background(Color.black)
            .navigationTitle("المؤقت")
            .onReceive(timer) { _ in
                guard isRunning, let endDate else { return }
                let left = endDate.timeIntervalSinceNow
                if left <= 0 {
                    finishTimer()
                } else {
                    remaining = left
                }
            }
        }
    }

    private var primaryButtonTitle: String {
        if isRunning { return "إيقاف" }
        if isPaused { return "استئناف" }
        return "بدء"
    }

    private func pickerColumn(title: String, range: Range<Int>, selection: Binding<Int>) -> some View {
        VStack(spacing: 4) {
            Picker(title, selection: selection) {
                ForEach(range, id: \.self) { value in
                    Text("\(value)").tag(value)
                }
            }
            .pickerStyle(.wheel)
            .clipped()
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func primaryAction() {
        if isRunning {
            remaining = max(0, endDate?.timeIntervalSinceNow ?? remaining)
            isRunning = false
            isPaused = true
            endDate = nil
            NotificationManager.shared.cancelTimerNotification()
        } else if isPaused {
            isRunning = true
            isPaused = false
            endDate = Date().addingTimeInterval(remaining)
            NotificationManager.shared.scheduleTimerNotification(seconds: remaining)
        } else {
            let duration = TimeInterval(selectedHours * 3600 + selectedMinutes * 60 + selectedSeconds)
            guard duration > 0 else { return }
            totalDuration = duration
            remaining = duration
            endDate = Date().addingTimeInterval(duration)
            isRunning = true
            isPaused = false
            NotificationManager.shared.scheduleTimerNotification(seconds: duration)
        }
    }

    private func cancelTimer() {
        isRunning = false
        isPaused = false
        remaining = 0
        totalDuration = 0
        endDate = nil
        NotificationManager.shared.cancelTimerNotification()
    }

    private func finishTimer() {
        isRunning = false
        isPaused = false
        remaining = 0
        endDate = nil
    }

    private func formatRemaining(_ interval: TimeInterval) -> String {
        let total = max(0, Int(ceil(interval)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%02d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
