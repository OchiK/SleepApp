import SwiftUI
import SwiftData

struct HistoryView: View {
    let storage: StorageService

    @Query(sort: \DiaryEntry.outOfBedAt, order: .reverse)
    private var entries: [DiaryEntry]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                if entries.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(entries) { entry in
                            NavigationLink {
                                DiaryEntryView(storage: storage, existingEntry: entry)
                            } label: {
                                HistoryRow(entry: entry)
                            }
                            .listRowBackground(Color.cardSurface)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteEntry(entry)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("History")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "moon.zzz")
                .font(.system(size: 48))
                .foregroundStyle(Color.seNeutral)
            Text("No sleep logs yet")
                .font(.roundedLabel())
                .foregroundStyle(Color.seNeutral)
            Text("Log your first night's sleep on the Log Sleep tab.")
                .font(.roundedFootnote())
                .foregroundStyle(Color.seNeutral)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private func deleteEntry(_ entry: DiaryEntry) {
        try? storage.deleteDiaryEntry(entry)
    }
}

// MARK: - Row

private struct HistoryRow: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(formattedDate)
                .font(.roundedLabel())
                .foregroundStyle(Color.onSurface)
            HStack(spacing: 12) {
                Label("\(entry.sleepSatisfaction)/10", systemImage: "star.fill")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.brandMid)
                Label(timeInBedKey, systemImage: "clock")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }
        }
        .padding(.vertical, 4)
    }

    private var formattedDate: String {
        entry.outOfBedAt.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    private var timeInBedKey: LocalizedStringKey {
        let total = max(0, Int(entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt)))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        return hours > 0 ? LocalizedStringKey("\(hours)h \(minutes)m in bed") : LocalizedStringKey("\(minutes)m in bed")
    }
}
