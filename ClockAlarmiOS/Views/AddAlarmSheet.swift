import SwiftUI

struct AddAlarmSheet: View {
    @EnvironmentObject private var store: AlarmStore
    @Environment(\.dismiss) private var dismiss

    let existingAlarm: AlarmItem?

    @State private var selectedTime: Date
    @State private var label: String
    @State private var repeatDays: Set<Weekday>
    @State private var snoozeEnabled: Bool
    @State private var sound: AlarmSound

    init(existingAlarm: AlarmItem?) {
        self.existingAlarm = existingAlarm
        if let alarm = existingAlarm {
            _selectedTime = State(initialValue: alarm.dateValue)
            _label = State(initialValue: alarm.label)
            _repeatDays = State(initialValue: alarm.repeatDays)
            _snoozeEnabled = State(initialValue: alarm.snoozeEnabled)
            _sound = State(initialValue: alarm.sound)
        } else {
            _selectedTime = State(initialValue: Date())
            _label = State(initialValue: "منبه")
            _repeatDays = State(initialValue: [])
            _snoozeEnabled = State(initialValue: true)
            _sound = State(initialValue: .defaultTone)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(
                        "الوقت",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .center)
                }

                Section {
                    HStack {
                        Text("التسمية")
                        TextField("منبه", text: $label)
                            .multilineTextAlignment(.leading)
                    }

                    Picker("النغمة", selection: $sound) {
                        ForEach(AlarmSound.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }

                    Toggle("غفوة (9 دقائق)", isOn: $snoozeEnabled)
                        .tint(.green)
                }

                Section("التكرار") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                        ForEach(Weekday.allCases) { day in
                            let isSelected = repeatDays.contains(day)
                            Button {
                                if isSelected {
                                    repeatDays.remove(day)
                                } else {
                                    repeatDays.insert(day)
                                }
                            } label: {
                                Text(day.shortName)
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity, minHeight: 38)
                                    .background(isSelected ? Color.orange : Color.secondary.opacity(0.2))
                                    .foregroundStyle(isSelected ? .black : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if let existingAlarm = existingAlarm {
                    Section {
                        Button(role: .destructive) {
                            store.delete(existingAlarm)
                            dismiss()
                        } label: {
                            Text("حذف المنبه")
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
            }
            .navigationTitle(existingAlarm == nil ? "إضافة منبه" : "تحرير المنبه")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إلغاء") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        saveAlarm()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func saveAlarm() {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        let hour = comps.hour ?? 7
        let minute = comps.minute ?? 0
        let cleanLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)

        if var updated = existingAlarm {
            updated.hour = hour
            updated.minute = minute
            updated.label = cleanLabel.isEmpty ? "منبه" : cleanLabel
            updated.repeatDays = repeatDays
            updated.snoozeEnabled = snoozeEnabled
            updated.sound = sound
            updated.isEnabled = true
            store.update(updated)
        } else {
            let newAlarm = AlarmItem(
                hour: hour,
                minute: minute,
                label: cleanLabel.isEmpty ? "منبه" : cleanLabel,
                repeatDays: repeatDays,
                isEnabled: true,
                snoozeEnabled: snoozeEnabled,
                sound: sound
            )
            store.add(newAlarm)
        }
    }
}
