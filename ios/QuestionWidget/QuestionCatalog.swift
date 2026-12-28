// GENERATED from assets/data/life_coach_questions.json. Do not edit by hand.
import Foundation

struct CoachQuestion: Identifiable {
    let id: String
    let category: String
    let en: String
    let uk: String
    let contextEn: String
    let contextUk: String

    func text(language: String) -> String { language == "uk" ? uk : en }
    func context(language: String) -> String? {
        let value = language == "uk" ? contextUk : contextEn
        return value.isEmpty ? nil : value
    }
}

enum QuestionCatalog {
    static let all: [CoachQuestion] = [
        CoachQuestion(id: "q01", category: "beliefs", en: "What belief or fear is holding you back from what you want?", uk: "Яке переконання або страх утримує вас від того, чого ви хочете?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q02", category: "beliefs", en: "What becomes possible when, instead of \"this is impossible\", you ask: \"How can I do this?\"", uk: "Що стає можливим, коли замість \"це неможливо\" ви запитуєте: \"Як мені це зробити?\"", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q03", category: "beliefs", en: "What would you do if you had a million dollars?", uk: "Що б ви зробили, якби у вас був мільйон доларів?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q04", category: "beliefs", en: "What kind of person would you become if money were no limitation?", uk: "Якою людиною ви стали б, якби гроші не були обмеженням?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q05", category: "calling", en: "What can I give to others?", uk: "Що я можу дати іншим?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q06", category: "calling", en: "What would you do if you did not have to think about money?", uk: "Чим би ви займалися, якби не треба було думати про гроші?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q07", category: "calling", en: "What do you truly want to do?", uk: "Чим ви справді хочете займатися?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q08", category: "calling", en: "What do you enjoy doing most in life?", uk: "Що найбільше в житті вам подобається робити?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q09", category: "goals", en: "What are your goals?", uk: "Які ваші цілі?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q10", category: "goals", en: "Who do you want to become?", uk: "Ким ви хочете стати?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q11", category: "goals", en: "What do you want to do for yourself and your family?", uk: "Що ви хочете зробити для себе і своєї сім'ї?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q12", category: "goals", en: "What contribution do you want to make to society?", uk: "Який внесок у суспільство ви хочете зробити?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q13", category: "goals", en: "What are your professional goals?", uk: "Які ваші професійні цілі?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q14", category: "goals", en: "Which abilities do you want to develop in yourself?", uk: "Які здібності ви хочете розвинути в собі?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q15", category: "goals", en: "What are your financial goals?", uk: "Які ваші фінансові цілі?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q16", category: "goals", en: "Will what you are doing right now help you achieve your goal?", uk: "Чи допоможе те, чим ви зараз займаєтеся, досягти вашої мети?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q17", category: "goals", en: "If you could achieve only one goal in 24 hours, which one would have the greatest positive effect on your life?", uk: "Якби ви могли досягти лише однієї мети за 24 години, яка мала б найбільший позитивний ефект на ваше життя?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q18", category: "time", en: "Are you using your time right now to its greatest benefit?", uk: "Чи витрачаєте ви зараз свій час з максимальною користю?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q19", category: "time", en: "What matters more to you: winning today or making your dreams come true in ten years?", uk: "Що для вас важливіше: виграти сьогодні чи втілити ваші мрії через десять років?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q20", category: "success", en: "What lesson can you take from a recent failure?", uk: "Який урок ви можете винести з недавньої невдачі?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q21", category: "success", en: "What benefit or opportunity is hidden inside your current problem?", uk: "Яку користь або можливість приховує ваша нинішня проблема?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q22", category: "coaching", en: "What else could you do in the situation that matters most to you right now?", uk: "Що ще ви могли б зробити у ситуації, яка зараз для вас найважливіша?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q23", category: "coaching", en: "If you knew the answer, what would you say?", uk: "Якби ви знали відповідь, що б ви сказали?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q24", category: "coaching", en: "What could the consequences of your decision be for you and for others?", uk: "Які можуть бути наслідки вашого рішення для вас та інших?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q25", category: "coaching", en: "What criteria do you use when making important decisions?", uk: "Якими критеріями ви користуєтеся, коли ухвалюєте важливі рішення?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q26", category: "coaching", en: "What is the hardest part of this for you right now?", uk: "Що зараз є для вас найважчим?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q27", category: "coaching", en: "What would you advise a person who found themselves in your situation?", uk: "Що б ви порадили людині, яка опинилася у вашій ситуації?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q28", category: "coaching", en: "In what ways could you achieve what you want?", uk: "Якими способами ви могли б досягти бажаного?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q29", category: "coaching", en: "What is one first step you could try to take?", uk: "Який один перший крок ви могли б спробувати зробити?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q30", category: "coaching", en: "What obstacles might stand in your way?", uk: "Які можливі перешкоди на вашому шляху?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q31", category: "coaching", en: "What support do you need?", uk: "Яка підтримка вам потрібна?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q32", category: "coaching", en: "How will you know that you have achieved it?", uk: "Як ви зрозумієте, що досягли цього?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q33", category: "coaching", en: "What does a successful resolution of your situation look like?", uk: "Як виглядає успішне розв'язання вашої ситуації?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q34", category: "coaching", en: "Why is this so important to you?", uk: "Чому це так важливо для вас?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q35", category: "coaching", en: "What will the consequences be if you change nothing?", uk: "Які будуть наслідки, якщо нічого не змінювати?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q36", category: "coaching", en: "What explanations have you used to justify your inaction?", uk: "Які пояснення ви використовували, щоб виправдати свою бездіяльність?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q37", category: "coaching", en: "When exactly will you take the next step?", uk: "Коли саме ви зробите наступний крок?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q38", category: "coaching", en: "What form of accountability could you create for yourself?", uk: "Яку форму підзвітності ви могли б створити для себе?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q39", category: "environment", en: "How does your environment influence your life?", uk: "Як оточення впливає на ваше життя?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q40", category: "environment", en: "What and who do you surround yourself with, and does it help you move forward?", uk: "Чим і ким ви себе оточуєте, і чи допомагає це вам рухатися вперед?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q41", category: "environment", en: "Who could become your helper on the way to your goal?", uk: "Хто міг би стати вашим помічником на шляху до мети?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q42", category: "action", en: "What is stopping you?", uk: "Що зупиняє саме вас?", contextEn: "", contextUk: ""),
        CoachQuestion(id: "q43", category: "reflection", en: "What did you learn last week?", uk: "Що ви вивчили минулого тижня?", contextEn: "If this is hard to answer, it is time for change. Whatever your age, you should learn something new every week.", contextUk: "Якщо на це важко відповісти, настав час для змін. Ваш вік не має значення, ви повинні дізнаватися щось нове щотижня."),
        CoachQuestion(id: "q44", category: "reflection", en: "What was your biggest achievement last week?", uk: "Яке ваше найбільше досягнення за минулий тиждень?", contextEn: "Reflecting on your achievements builds confidence and satisfaction, and helps you track your progress.", contextUk: "Роздуми над досягненнями дають відчуття впевненості та задоволеності і допомагають відстежити прогрес."),
        CoachQuestion(id: "q45", category: "reflection", en: "What moment last week was unforgettable, and why?", uk: "Який момент минулого тижня був незабутнім і чому?", contextEn: "This helps you discover new interests, goals and preferences, and add variety to how you spend your time.", contextUk: "Так ви зможете відкрити для себе нові захоплення, цілі та уподобання і урізноманітнити проведення часу."),
        CoachQuestion(id: "q46", category: "reflection", en: "What is the number one goal you must achieve this week?", uk: "Яка мета №1, яку ви маєте досягти цього тижня?", contextEn: "Everything else is secondary and should be treated that way, without forgetting the secondary tasks.", contextUk: "Все інше другорядне, і ставитися до нього треба саме так, не забуваючи про вторинні завдання."),
        CoachQuestion(id: "q47", category: "reflection", en: "What can you do right now to make next week less stressful?", uk: "Що ви можете зробити прямо зараз, щоб наступний тиждень був менш напруженим?", contextEn: "Put reminders in your calendar: groceries, laundry, fuel for the car. Organize yourself in advance.", contextUk: "Позначте нагадування у календарі: сходити за продуктами, зайнятися пранням, заправити автомобіль. Організуйте себе заздалегідь."),
        CoachQuestion(id: "q48", category: "reflection", en: "What did you struggle with in the past that could affect next week?", uk: "Що з того, з чим ви боролися в минулому, може торкнутися наступного тижня?", contextEn: "Learn from that struggle and prepare yourself better for similar situations.", contextUk: "Візьміть досвід із цієї боротьби і краще підготуйте себе до подібних ситуацій."),
        CoachQuestion(id: "q49", category: "reflection", en: "What did you waste time on last week?", uk: "На що ви витратили час даремно минулого тижня?", contextEn: "Try to avoid it in the future and limit what distracts you.", contextUk: "Намагайтеся уникати цього в майбутньому і обмежте те, що вас відволікає."),
        CoachQuestion(id: "q50", category: "reflection", en: "Are you carrying any extra baggage into next week?", uk: "Чи несете ви з собою на наступний тиждень якийсь зайвий багаж?", contextEn: "Physical or psychological clutter has to go. Remove the excess and clarity will follow.", contextUk: "Чи то фізичний безлад чи психологічний, його треба ліквідувати. Усуньте зайве, і з'явиться ясність."),
        CoachQuestion(id: "q51", category: "reflection", en: "What have you been avoiding that needs to be done?", uk: "Що з того, що ви уникаєте, потрібно зробити?", contextEn: "List each task with the time it will take, and start Monday morning with the tasks of two minutes or less.", contextUk: "Складіть список, де навпроти кожного завдання вказано час на нього, і почніть ранок понеділка із завдань на дві хвилини і менше."),
        CoachQuestion(id: "q52", category: "reflection", en: "What opportunities are lying right on the surface?", uk: "Які можливості лежать на поверхні?", contextEn: "If they are still available and you want them, make a plan to take them next week.", contextUk: "Якщо вони ще доступні і ви хочете їх отримати, складіть план, як зробити це наступного тижня."),
        CoachQuestion(id: "q53", category: "reflection", en: "Is there someone you want to talk to?", uk: "Чи є хтось, з ким ви хочете поговорити?", contextEn: "Regular communication can resolve a conflict before it peaks. Keep up your relationships.", contextUk: "Регулярне спілкування може вирішити конфлікт, перш ніж він досягне кульмінації. Підтримуйте стосунки з людьми навколо."),
        CoachQuestion(id: "q54", category: "reflection", en: "Is there someone you should say thank you to?", uk: "Чи є хтось, кому ви повинні сказати \"дякую\"?", contextEn: "Take time every week to thank the people who helped you. Your gesture will not go unnoticed.", contextUk: "Щотижня приділяйте час, щоб віддячити людям, які вам допомогли. Ваш жест не залишиться непоміченим."),
        CoachQuestion(id: "q55", category: "reflection", en: "Is there someone you want to help?", uk: "Чи є хтось, кому ви хочете допомогти?", contextEn: "The surest way to get what you want is to help others get what they want. People remember kindness.", contextUk: "Найвірніший спосіб отримати те, що ви хочете, це допомогти іншим отримати те, що хочуть вони. Люди пам'ятають добро."),
        CoachQuestion(id: "q56", category: "reflection", en: "What are your top three goals for the next three years?", uk: "Якими є ваші головні три цілі на найближчі три роки?", contextEn: "You will never succeed in life if you do not set yourself a real goal.", contextUk: "Ви ніколи не досягнете успіху в житті, якщо не встановите для себе реальної мети."),
        CoachQuestion(id: "q57", category: "reflection", en: "Which of your recent actions moved you closer to your goal?", uk: "Яка з ваших недавніх дій просунула вас ближче до вашої мети?", contextEn: "If you cannot remember one, it is time to change something.", contextUk: "Якщо ви не можете згадати таку дію, настав час щось змінювати."),
        CoachQuestion(id: "q58", category: "reflection", en: "What is your next step toward your goal?", uk: "Яким є ваш наступний крок для досягнення мети?", contextEn: "Knowing each step is the key to completing the whole.", contextUk: "Знання кожного кроку є ключем до виконання цілого."),
        CoachQuestion(id: "q59", category: "reflection", en: "What are you looking forward to next week?", uk: "Чого ви з нетерпінням чекаєте наступного тижня?", contextEn: "The answer can motivate you. If you cannot answer, plan something to look forward to.", contextUk: "Відповідь може стати вашою мотивацією. Якщо відповісти не можете, намітьте собі те, чого чекатимете."),
        CoachQuestion(id: "q60", category: "reflection", en: "What are your fears?", uk: "Які ваші страхи?", contextEn: "Face your fears consciously every week and work gradually on eliminating them.", contextUk: "Свідомо звертайтеся до своїх страхів щотижня і поступово працюйте над їх ліквідацією."),
        CoachQuestion(id: "q61", category: "reflection", en: "What are you most grateful for?", uk: "За що ви найбільше вдячні?", contextEn: "This is a good way to keep things in perspective and lose sight of nothing.", contextUk: "Це хороший спосіб дивитися на речі в перспективі і нічого не втрачати з уваги."),
        CoachQuestion(id: "q62", category: "reflection", en: "If next week were the last of your life, how would you spend it?", uk: "Якби наступний тиждень був останнім у вашому житті, як би ви його провели?", contextEn: "Life is short. Spend more time with the people close to you.", contextUk: "Життя коротке. Проводьте більше часу з близькими.")
    ]
    static func question(id: String) -> CoachQuestion? {
        all.first { $0.id == id }
    }
}
