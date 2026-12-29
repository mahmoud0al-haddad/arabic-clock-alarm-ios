import SwiftUI

struct WorldClockView: View {
    @EnvironmentObject private var store: AlarmStore
    @State private var showAddCity = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                List {
                    ForEach(store.worldCities) { city in
                        WorldClockRow(city: city, now: context.date)
                            .listRowBackground(Color.black)
                    }
                    .onDelete(perform: store.deleteCities)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color.black)
            }
            .navigationTitle("الساعة العالمية")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddCity = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddCity) {
                AddCitySheet()
            }
        }
    }
}

private struct WorldClockRow: View {
    let city: WorldCity
    let now: Date

    private var formattedTime: String {
        let f = DateFormatter()
        f.timeZone = city.timeZone
        f.dateFormat = "hh:mm"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: now)
    }

    private var periodText: String {
        let f = DateFormatter()
        f.timeZone = city.timeZone
        f.dateFormat = "HH"
        let hour = Int(f.string(from: now)) ?? 0
        return hour >= 12 ? "م" : "ص"
    }

    private var relativeSummary: String {
        let diffSeconds = city.timeZone.secondsFromGMT(for: now) - TimeZone.current.secondsFromGMT(for: now)
        let diffHours = diffSeconds / 3600

        var localCal = Calendar(identifier: .gregorian)
        localCal.timeZone = .current
        var cityCal = Calendar(identifier: .gregorian)
        cityCal.timeZone = city.timeZone

        let refCal = Calendar(identifier: .gregorian)
        let localDayDate = refCal.date(from: localCal.dateComponents([.year, .month, .day], from: now)) ?? now
        let cityDayDate = refCal.date(from: cityCal.dateComponents([.year, .month, .day], from: now)) ?? now
        let dayDiff = refCal.dateComponents([.day], from: localDayDate, to: cityDayDate).day ?? 0

        let dayText: String
        if dayDiff == 0 {
            dayText = "اليوم"
        } else if dayDiff > 0 {
            dayText = "غداً"
        } else {
            dayText = "أمس"
        }

        if diffHours == 0 { return "\(dayText)، نفس التوقيت" }
        return diffHours > 0 ? "\(dayText)، +\(diffHours) س" : "\(dayText)، \(diffHours) س"
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(relativeSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(city.arabicName)
                    .font(.title2.weight(.medium))
            }
            Spacer()
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(formattedTime)
                    .font(.system(size: 44, weight: .ultraLight))
                    .monospacedDigit()
                Text(periodText)
                    .font(.title3.weight(.light))
            }
        }
        .padding(.vertical, 6)
    }
}

private struct AddCitySheet: View {
    @EnvironmentObject private var store: AlarmStore
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var filtered: [WorldCity] {
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            return WorldCity.catalog
        }
        return WorldCity.catalog.filter {
            $0.arabicName.contains(searchText) ||
            $0.timeZoneIdentifier.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { city in
                Button {
                    store.addCity(city)
                    dismiss()
                } label: {
                    HStack {
                        Text(city.arabicName)
                            .foregroundStyle(.primary)
                        Spacer()
                        if store.worldCities.contains(city) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "ابحث عن مدينة")
            .navigationTitle("اختر مدينة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إلغاء") { dismiss() }
                }
            }
        }
    }
}
