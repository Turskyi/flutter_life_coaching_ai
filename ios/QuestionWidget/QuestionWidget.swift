import SwiftUI
import WidgetKit
import AppIntents

private let lifeCoachQuestionWidgetKind = "LifeCoachQuestionWidget"

struct LifeCoachQuestionEntry: TimelineEntry {
    let date: Date
    let questionId: String
    let instanceId: String
    let language: String
}

struct LifeCoachQuestionProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeCoachQuestionEntry {
        LifeCoachQuestionEntry(date: Date(), questionId: "q17", instanceId: "preview-en", language: "en")
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeCoachQuestionEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeCoachQuestionEntry>) -> Void) {
        let entry = makeEntry()
        let today = Calendar.current.startOfDay(for: Date())
        let nextMidnight = Calendar.current.date(byAdding: .day, value: 1, to: today)
            ?? Date().addingTimeInterval(24 * 60 * 60)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }

    private func makeEntry() -> LifeCoachQuestionEntry {
        let selection = QuestionWidgetStore().current()
        return LifeCoachQuestionEntry(
            date: Date(),
            questionId: selection.questionId,
            instanceId: selection.instanceId,
            language: selection.language
        )
    }
}

struct LifeCoachQuestionWidget: Widget {
    let kind = lifeCoachQuestionWidgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeCoachQuestionProvider()) { entry in
            LifeCoachQuestionEntryView(entry: entry)
        }
        .configurationDisplayName(NSLocalizedString("Life Coach Question", comment: "Widget gallery name"))
        .description(NSLocalizedString("A daily question to help you reflect.", comment: "Widget gallery description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct LifeCoachQuestionEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LifeCoachQuestionEntry

    private var question: CoachQuestion {
        QuestionCatalog.question(id: entry.questionId) ?? QuestionCatalog.all[0]
    }

    private var isUkrainian: Bool { entry.language == "uk" }

    private var chatURL: URL {
        var components = URLComponents()
        components.scheme = "lifecoaching"
        components.host = "chat"
        components.path = "/question"
        components.queryItems = [
            URLQueryItem(name: "questionId", value: question.id),
            URLQueryItem(name: "instanceId", value: entry.instanceId)
        ]
        return components.url ?? URL(string: "lifecoaching://chat/question")!
    }

    @ViewBuilder
    var body: some View {
        if #available(iOS 17.0, macOS 14.0, *) {
            widgetContent
                .containerBackground(for: .widget) {
                    Color.primary.opacity(0.045)
                }
                .widgetURL(chatURL)
                .accessibilityElement(children: .contain)
        } else {
            widgetContent
                .background(Color.primary.opacity(0.045))
                .widgetURL(chatURL)
                .accessibilityElement(children: .contain)
        }
    }

    private var widgetContent: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 7 : 10) {
            HStack(alignment: .top, spacing: 6) {
                Text(isUkrainian ? "Питання коуча" : "Life Coach Question")
                    .font(.system(size: family == .systemSmall ? 12 : 14, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 2)
                refreshControl
            }

            Text(question.text(language: entry.language))
                .font(.system(size: questionFontSize, weight: .semibold, design: .rounded))
                .lineLimit(questionLineLimit)
                .minimumScaleFactor(0.55)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            if family == .systemLarge, let context = question.context(language: entry.language) {
                Text(context)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .lineLimit(5)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if family != .systemSmall {
                Spacer(minLength: 0)
                Text(isUkrainian ? "Натисніть, щоб відповісти" : "Tap to answer")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(family == .systemSmall ? 12 : 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var refreshControl: some View {
        if #available(iOS 17.0, macOS 14.0, *) {
            Button(intent: RefreshLifeCoachQuestionIntent()) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.primary.opacity(0.08)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isUkrainian ? "Інше питання" : "Another question")
        }
    }

    private var questionFontSize: CGFloat {
        switch family {
        case .systemSmall: return 16
        case .systemMedium: return 19
        default: return 22
        }
    }

    private var questionLineLimit: Int {
        switch family {
        case .systemSmall: return 7
        case .systemMedium: return 6
        default: return 9
        }
    }
}

@available(iOS 17.0, macOS 14.0, *)
struct RefreshLifeCoachQuestionIntent: AppIntent {
    static var title: LocalizedStringResource = "Another question"
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult {
        _ = QuestionWidgetStore().refresh()
        WidgetCenter.shared.reloadTimelines(ofKind: lifeCoachQuestionWidgetKind)
        return .result()
    }
}

struct LifeCoachQuestionWidgetPreviews: PreviewProvider {
    static let english = LifeCoachQuestionEntry(date: Date(), questionId: "q17", instanceId: "preview-en", language: "en")
    static let ukrainian = LifeCoachQuestionEntry(date: Date(), questionId: "q17", instanceId: "preview-uk", language: "uk")

    static var previews: some View {
        Group {
            preview(english, .systemSmall, .light)
            preview(english, .systemSmall, .dark)
            preview(ukrainian, .systemSmall, .light)
            preview(ukrainian, .systemSmall, .dark)
            preview(english, .systemMedium, .light)
            preview(english, .systemMedium, .dark)
            preview(ukrainian, .systemMedium, .light)
            preview(ukrainian, .systemMedium, .dark)
            preview(english, .systemLarge, .light)
            preview(english, .systemLarge, .dark)
            preview(ukrainian, .systemLarge, .light)
            preview(ukrainian, .systemLarge, .dark)
        }
    }

    private static func preview(_ entry: LifeCoachQuestionEntry, _ family: WidgetFamily, _ scheme: ColorScheme) -> some View {
        LifeCoachQuestionEntryView(entry: entry)
            .previewContext(WidgetPreviewContext(family: family))
            .environment(\.colorScheme, scheme)
    }
}
