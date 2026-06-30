import SwiftUI

// MARK: - Sleep School (Lesson List)

struct SleepSchoolView: View {
    @ObservedObject var store: LessonProgressStore
    @State private var selectedLesson: CBTILesson?

    private let lessons = CBTILesson.curriculum

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        progressHeader
                        lessonList
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Sleep School")
            .sheet(item: $selectedLesson) { lesson in
                LessonReaderView(initialLessonID: lesson.id, store: store)
            }
        }
    }

    // MARK: Progress Header

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Sleep Conditioning Curriculum")
                .sectionLabelStyle()
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(store.completedCount)")
                    .font(.serifTitle2())
                    .foregroundStyle(Color.brand)
                Text("of 5 lessons completed")
                    .font(.roundedSubhead())
                    .foregroundStyle(Color.seNeutral)
                Spacer()
            }
            ProgressView(value: Double(store.completedCount), total: 5)
                .tint(Color.brand)
        }
        .cardStyle()
    }

    // MARK: Lesson List

    private var lessonList: some View {
        VStack(spacing: 0) {
            ForEach(lessons) { lesson in
                let status = store.status(for: lesson)
                Button {
                    if status != .locked {
                        selectedLesson = lesson
                    }
                } label: {
                    LessonRow(lesson: lesson, status: status)
                }
                .buttonStyle(.plain)
                if lesson.id != lessons.last?.id {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .background(Color.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DesignRadius.lg, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

// MARK: - Lesson Row

private struct LessonRow: View {
    let lesson: CBTILesson
    let status: LessonProgressStore.LessonStatus

    var body: some View {
        HStack(spacing: 14) {
            iconView
            VStack(alignment: .leading, spacing: 3) {
                Text(LocalizedStringKey(lesson.title))
                    .font(.roundedLabel())
                    .foregroundStyle(titleColor)
                Text(LocalizedStringKey(lesson.summary))
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            statusBadge
        }
        .padding(16)
        .contentShape(Rectangle())
    }

    private var iconView: some View {
        ZStack {
            Circle()
                .fill(iconBgColor)
                .frame(width: 40, height: 40)
            Image(systemName: iconSymbol)
                .font(.system(size: 17))
                .foregroundStyle(iconFgColor)
        }
    }

    private var iconSymbol: String {
        switch status {
        case .completed: return "checkmark.circle.fill"
        case .nextUp:    return lesson.symbolName
        case .locked:    return "lock.fill"
        }
    }

    private var iconBgColor: Color {
        switch status {
        case .completed: return Color.secondaryContainer
        case .nextUp:    return Color.primaryContainer
        case .locked:    return Color.seNeutral.opacity(0.12)
        }
    }

    private var iconFgColor: Color {
        switch status {
        case .completed: return Color.brandAction
        case .nextUp:    return Color.brand
        case .locked:    return Color.seNeutral
        }
    }

    private var titleColor: Color {
        status == .locked ? Color.seNeutral : Color.onSurface
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch status {
        case .completed:
            Text("Completed")
                .font(.roundedCaption2())
                .foregroundStyle(Color.brandAction)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondaryContainer)
                .clipShape(Capsule())
        case .nextUp:
            Text("Next Up")
                .font(.roundedCaption2())
                .foregroundStyle(Color.brand)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.primaryContainer)
                .clipShape(Capsule())
        case .locked:
            EmptyView()
        }
    }
}

// MARK: - Swipeable Lesson Reader

struct LessonReaderView: View {
    @ObservedObject var store: LessonProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedLessonID: Int

    init(initialLessonID: Int, store: LessonProgressStore) {
        self.store = store
        _selectedLessonID = State(initialValue: initialLessonID)
    }

    private var availableLessons: [CBTILesson] {
        CBTILesson.curriculum.filter { store.status(for: $0) != .locked }
    }

    private var selectedLesson: CBTILesson? {
        CBTILesson.curriculum.first { $0.id == selectedLessonID }
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedLessonID) {
                ForEach(availableLessons) { lesson in
                    LessonPage(lesson: lesson, store: store)
                        .tag(lesson.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle(LocalizedStringKey(selectedLesson?.title ?? "Sleep School"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.roundedLabel())
                }
            }
        }
    }
}

private struct LessonPage: View {
    let lesson: CBTILesson
    @ObservedObject var store: LessonProgressStore

    private var isCompleted: Bool { store.completedIDs.contains(lesson.id) }

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroSymbol
                    titleSection
                    Divider()
                    bodySection
                    if !lesson.tips.isEmpty { tipSection }
                    citationSection
                    completionButton
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 60)
            }
        }
    }

    // MARK: Sections

    private var heroSymbol: some View {
        HStack {
            Spacer()
            Image(systemName: lesson.symbolName)
                .font(.system(size: 60))
                .foregroundStyle(Color.brand)
                .padding(.top, 8)
            Spacer()
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(lesson.title))
                .font(.serifTitle2())
                .foregroundStyle(Color.onSurface)
            Text(LocalizedStringKey(lesson.summary))
                .font(.roundedBody())
                .foregroundStyle(Color.seNeutral)
        }
    }

    private var bodySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(lesson.paragraphs, id: \.self) { para in
                Text(LocalizedStringKey(para))
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                    .lineSpacing(4)
            }
        }
    }

    private var tipSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Key Takeaways")
                .sectionLabelStyle()
            VStack(alignment: .leading, spacing: 10) {
                ForEach(lesson.tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.body)
                            .foregroundStyle(Color.brand)
                            .frame(width: 20)
                        Text(LocalizedStringKey(tip))
                            .font(.roundedSubhead())
                            .foregroundStyle(Color.onSurface)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.primaryContainer)
        .clipShape(RoundedRectangle(cornerRadius: DesignRadius.md, style: .continuous))
    }

    private var citationSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Research References")
                .sectionLabelStyle()
            Text(verbatim: lesson.citation)
                .font(.roundedFootnote())
                .foregroundStyle(Color.seNeutral)
        }
        .padding(12)
        .background(Color.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DesignRadius.sm, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DesignRadius.sm, style: .continuous)
                .stroke(Color.seNeutral.opacity(0.2), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var completionButton: some View {
        if isCompleted {
            HStack {
                Spacer()
                Label("Lesson Completed", systemImage: "checkmark.seal.fill")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.brandAction)
                Spacer()
            }
            .padding(.top, 4)
        } else {
            Button {
                store.markCompleted(lesson.id)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Mark as Read")
                }
                .frame(maxWidth: .infinity)
                .font(.roundedLabel())
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 4)
        }
    }
}
