import SwiftUI

struct AlarmListView: View {
    @EnvironmentObject private var store: AlarmStore
    @State private var showAddSheet = false
    @State private var editingAlarm: AlarmItem?

    var body: some View {
        NavigationStack {
            List {
                if store.alarms.isEmpty {
                    ContentUnavailableView(
                        "لا توجد منبهات",
                        systemImage: "alarm",
                        description: Text("اضغط على زر + لإضافة منبه جديد.")
                    )
                    .listRowBackground(Color.black)
                } else {
                    Section {
                        ForEach(store.alarms) { alarm in
                            AlarmRow(
                                alarm: alarm,
                                onToggle: { store.toggle(alarm) },
                                onTap: { editingAlarm = alarm }
                            )
                            .listRowBackground(Color.black)
                        }
                        .onDelete(perform: store.delete)
                    } header: {
                        Text("منبهاتي")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("المنبه")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddAlarmSheet(existingAlarm: nil)
            }
            .sheet(item: $editingAlarm) { alarm in
                AddAlarmSheet(existingAlarm: alarm)
            }
        }
    }
}

private struct AlarmRow: View {
    let alarm: AlarmItem
    let onToggle: () -> Void
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(alarm.formattedTime)
                        .font(.system(size: 48, weight: .ultraLight))
                        .monospacedDigit()
                    Text(alarm.periodText)
                        .font(.title2.weight(.light))
                }
                .foregroundStyle(alarm.isEnabled ? .primary : .secondary)

                Text(alarm.repeatDays.isEmpty ? alarm.label : "\(alarm.label)، \(alarm.repeatSummary)")
                    .font(.subheadline)
                    .foregroundStyle(alarm.isEnabled ? .secondary : .tertiary)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)

            Spacer()

            Toggle(
                "",
                isOn: Binding(
                    get: { alarm.isEnabled },
                    set: { _ in onToggle() }
                )
            )
            .labelsHidden()
            .tint(.green)
        }
        .padding(.vertical, 6)
    }
}
