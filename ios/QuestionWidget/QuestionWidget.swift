import SwiftUI
import WidgetKit
import AppIntents

private let lifeCoachQuestionWidgetKind = "LifeCoachQuestionWidget"

private enum LifeCoachWidgetPalette {
    static let light = LinearGradient(
        stops: [
            Gradient.Stop(
                color: Color(red: 15.0 / 255.0, green: 118.0 / 255.0, blue: 110.0 / 255.0),
                location: 0.0
            ),
            Gradient.Stop(
                color: Color(red: 37.0 / 255.0, green: 99.0 / 255.0, blue: 235.0 / 255.0),
                location: 0.52
            ),
            Gradient.Stop(
                color: Color(red: 124.0 / 255.0, green: 58.0 / 255.0, blue: 237.0 / 255.0),
                location: 1.0
            )
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let dark = LinearGradient(
        stops: [
            Gradient.Stop(
                color: Color(red: 4.0 / 255.0, green: 47.0 / 255.0, blue: 46.0 / 255.0),
                location: 0.0
            ),
            Gradient.Stop(
                color: Color(red: 30.0 / 255.0, green: 58.0 / 255.0, blue: 138.0 / 255.0),
                location: 0.52
            ),
            Gradient.Stop(
                color: Color(red: 76.0 / 255.0, green: 29.0 / 255.0, blue: 149.0 / 255.0),
                location: 1.0
            )
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func background(for colorScheme: ColorScheme) -> LinearGradient {
        if colorScheme == .dark {
            return dark
        } else {
            return light
        }
    }
}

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
    @Environment(\.colorScheme) private var colorScheme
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
                    widgetBackground
                }
                .widgetURL(chatURL)
                .accessibilityElement(children: .contain)
        } else {
            widgetContent
                .background(widgetBackground)
                .widgetURL(chatURL)
                .accessibilityElement(children: .contain)
        }
    }

    private var widgetBackground: some View {
        Rectangle()
            .fill(LifeCoachWidgetPalette.background(for: colorScheme))
            .overlay(alignment: .bottomTrailing) {
                if family != .systemSmall {
                    Text("?")
                        .font(.system(size: watermarkFontSize, weight: .black, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.10))
                        .offset(x: 36, y: 62)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .clipped()
    }

    private var widgetContent: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 7 : 10) {
            HStack(alignment: .top, spacing: 6) {
                Text(isUkrainian ? "Питання коуча" : "Life Coach Question")
                    .font(.system(size: family == .systemSmall ? 12 : 14, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(Color.white.opacity(0.85))
                Spacer(minLength: 2)
                refreshControl
            }

            Text(question.text(language: entry.language))
                .font(.system(size: questionFontSize, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(questionLineLimit)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)

            if family == .systemLarge, let context = question.context(language: entry.language) {
                Text(context)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .lineLimit(4)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(Color.white.opacity(0.88))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if family != .systemSmall {
                Text(isUkrainian ? "Натисніть, щоб відповісти" : "Tap to answer")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.78))
            }
        }
        .padding(family == .systemSmall ? 12 : 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var refreshControl: some View {
        if #available(iOS 17.0, macOS 14.0, *) {
            Button(intent: RefreshLifeCoachQuestionIntent()) {
                Image(systemName: "shuffle")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(
                        Circle().fill(
                            Color.white.opacity(colorScheme == .dark ? 0.14 : 0.18)
                        )
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isUkrainian ? "Інше питання" : "Another question")
        }
    }

    private var watermarkFontSize: CGFloat {
        if family == .systemLarge {
            return 290
        } else {
            return 185
        }
    }

    private var questionFontSize: CGFloat {
        switch family {
        case .systemSmall: return 18
        case .systemMedium: return 24
        default: return 30
        }
    }

    private var questionLineLimit: Int {
        switch family {
        case .systemSmall: return 10
        case .systemMedium: return 9
        default: return 12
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
    static let longestEnglish = LifeCoachQuestionEntry(
        date: Date(),
        questionId: "q17",
        instanceId: "preview-en-longest",
        language: "en"
    )
    static let longestUkrainian = LifeCoachQuestionEntry(
        date: Date(),
        questionId: "q17",
        instanceId: "preview-uk-longest",
        language: "uk"
    )
    static let contextualEnglish = LifeCoachQuestionEntry(
        date: Date(),
        questionId: "q43",
        instanceId: "preview-en-context",
        language: "en"
    )
    static let contextualUkrainian = LifeCoachQuestionEntry(
        date: Date(),
        questionId: "q43",
        instanceId: "preview-uk-context",
        language: "uk"
    )

    static var previews: some View {
        Group {
            preview(longestEnglish, .systemSmall, .light)
            preview(longestEnglish, .systemSmall, .dark)
            preview(longestUkrainian, .systemSmall, .light)
            preview(longestUkrainian, .systemSmall, .dark)
            preview(longestEnglish, .systemMedium, .light)
            preview(longestEnglish, .systemMedium, .dark)
            preview(longestUkrainian, .systemMedium, .light)
            preview(longestUkrainian, .systemMedium, .dark)
            preview(longestEnglish, .systemLarge, .light)
            preview(longestEnglish, .systemLarge, .dark)
            preview(longestUkrainian, .systemLarge, .light)
            preview(longestUkrainian, .systemLarge, .dark)
            preview(contextualEnglish, .systemLarge, .light)
            preview(contextualEnglish, .systemLarge, .dark)
            preview(contextualUkrainian, .systemLarge, .light)
            preview(contextualUkrainian, .systemLarge, .dark)
        }
    }

    private static func preview(_ entry: LifeCoachQuestionEntry, _ family: WidgetFamily, _ scheme: ColorScheme) -> some View {
        LifeCoachQuestionEntryView(entry: entry)
            .previewContext(WidgetPreviewContext(family: family))
            .environment(\.colorScheme, scheme)
    }
}
