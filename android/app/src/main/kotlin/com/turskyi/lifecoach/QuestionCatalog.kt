// GENERATED from assets/data/life_coach_questions.json. Do not edit by hand.
package com.turskyi.lifecoach

data class CoachQuestion(
    val id: String,
    val category: String,
    val en: String,
    val uk: String,
    val contextEn: String,
    val contextUk: String,
) {
    fun text(language: String): String = if (language == "uk") uk else en
    fun context(language: String): String? =
        (if (language == "uk") contextUk else contextEn).takeIf { it.isNotEmpty() }
}

object QuestionCatalog {
    val all: List<CoachQuestion> = listOf(
        CoachQuestion("q01", "beliefs", "What belief or fear is holding you back from what you want?", "Яке переконання або страх утримує вас від того, чого ви хочете?", "", ""),
        CoachQuestion("q02", "beliefs", "What becomes possible when, instead of \"this is impossible\", you ask: \"How can I do this?\"", "Що стає можливим, коли замість \"це неможливо\" ви запитуєте: \"Як мені це зробити?\"", "", ""),
        CoachQuestion("q03", "beliefs", "What would you do if you had a million dollars?", "Що б ви зробили, якби у вас був мільйон доларів?", "", ""),
        CoachQuestion("q04", "beliefs", "What kind of person would you become if money were no limitation?", "Якою людиною ви стали б, якби гроші не були обмеженням?", "", ""),
        CoachQuestion("q05", "calling", "What can I give to others?", "Що я можу дати іншим?", "", ""),
        CoachQuestion("q06", "calling", "What would you do if you did not have to think about money?", "Чим би ви займалися, якби не треба було думати про гроші?", "", ""),
        CoachQuestion("q07", "calling", "What do you truly want to do?", "Чим ви справді хочете займатися?", "", ""),
        CoachQuestion("q08", "calling", "What do you enjoy doing most in life?", "Що найбільше в житті вам подобається робити?", "", ""),
        CoachQuestion("q09", "goals", "What are your goals?", "Які ваші цілі?", "", ""),
        CoachQuestion("q10", "goals", "Who do you want to become?", "Ким ви хочете стати?", "", ""),
        CoachQuestion("q11", "goals", "What do you want to do for yourself and your family?", "Що ви хочете зробити для себе і своєї сім'ї?", "", ""),
        CoachQuestion("q12", "goals", "What contribution do you want to make to society?", "Який внесок у суспільство ви хочете зробити?", "", ""),
        CoachQuestion("q13", "goals", "What are your professional goals?", "Які ваші професійні цілі?", "", ""),
        CoachQuestion("q14", "goals", "Which abilities do you want to develop in yourself?", "Які здібності ви хочете розвинути в собі?", "", ""),
        CoachQuestion("q15", "goals", "What are your financial goals?", "Які ваші фінансові цілі?", "", ""),
        CoachQuestion("q16", "goals", "Will what you are doing right now help you achieve your goal?", "Чи допоможе те, чим ви зараз займаєтеся, досягти вашої мети?", "", ""),
        CoachQuestion("q17", "goals", "If you could achieve only one goal in 24 hours, which one would have the greatest positive effect on your life?", "Якби ви могли досягти лише однієї мети за 24 години, яка мала б найбільший позитивний ефект на ваше життя?", "", ""),
        CoachQuestion("q18", "time", "Are you using your time right now to its greatest benefit?", "Чи витрачаєте ви зараз свій час з максимальною користю?", "", ""),
        CoachQuestion("q19", "time", "What matters more to you: winning today or making your dreams come true in ten years?", "Що для вас важливіше: виграти сьогодні чи втілити ваші мрії через десять років?", "", ""),
        CoachQuestion("q20", "success", "What lesson can you take from a recent failure?", "Який урок ви можете винести з недавньої невдачі?", "", ""),
        CoachQuestion("q21", "success", "What benefit or opportunity is hidden inside your current problem?", "Яку користь або можливість приховує ваша нинішня проблема?", "", ""),
        CoachQuestion("q22", "coaching", "What else could you do in the situation that matters most to you right now?", "Що ще ви могли б зробити у ситуації, яка зараз для вас найважливіша?", "", ""),
        CoachQuestion("q23", "coaching", "If you knew the answer, what would you say?", "Якби ви знали відповідь, що б ви сказали?", "", ""),
        CoachQuestion("q24", "coaching", "What could the consequences of your decision be for you and for others?", "Які можуть бути наслідки вашого рішення для вас та інших?", "", ""),
        CoachQuestion("q25", "coaching", "What criteria do you use when making important decisions?", "Якими критеріями ви користуєтеся, коли ухвалюєте важливі рішення?", "", ""),
        CoachQuestion("q26", "coaching", "What is the hardest part of this for you right now?", "Що зараз є для вас найважчим?", "", ""),
        CoachQuestion("q27", "coaching", "What would you advise a person who found themselves in your situation?", "Що б ви порадили людині, яка опинилася у вашій ситуації?", "", ""),
        CoachQuestion("q28", "coaching", "In what ways could you achieve what you want?", "Якими способами ви могли б досягти бажаного?", "", ""),
        CoachQuestion("q29", "coaching", "What is one first step you could try to take?", "Який один перший крок ви могли б спробувати зробити?", "", ""),
        CoachQuestion("q30", "coaching", "What obstacles might stand in your way?", "Які можливі перешкоди на вашому шляху?", "", ""),
        CoachQuestion("q31", "coaching", "What support do you need?", "Яка підтримка вам потрібна?", "", ""),
        CoachQuestion("q32", "coaching", "How will you know that you have achieved it?", "Як ви зрозумієте, що досягли цього?", "", ""),
        CoachQuestion("q33", "coaching", "What does a successful resolution of your situation look like?", "Як виглядає успішне розв'язання вашої ситуації?", "", ""),
        CoachQuestion("q34", "coaching", "Why is this so important to you?", "Чому це так важливо для вас?", "", ""),
        CoachQuestion("q35", "coaching", "What will the consequences be if you change nothing?", "Які будуть наслідки, якщо нічого не змінювати?", "", ""),
        CoachQuestion("q36", "coaching", "What explanations have you used to justify your inaction?", "Які пояснення ви використовували, щоб виправдати свою бездіяльність?", "", ""),
        CoachQuestion("q37", "coaching", "When exactly will you take the next step?", "Коли саме ви зробите наступний крок?", "", ""),
        CoachQuestion("q38", "coaching", "What form of accountability could you create for yourself?", "Яку форму підзвітності ви могли б створити для себе?", "", ""),
        CoachQuestion("q39", "environment", "How does your environment influence your life?", "Як оточення впливає на ваше життя?", "", ""),
        CoachQuestion("q40", "environment", "What and who do you surround yourself with, and does it help you move forward?", "Чим і ким ви себе оточуєте, і чи допомагає це вам рухатися вперед?", "", ""),
        CoachQuestion("q41", "environment", "Who could become your helper on the way to your goal?", "Хто міг би стати вашим помічником на шляху до мети?", "", ""),
        CoachQuestion("q42", "action", "What is stopping you?", "Що зупиняє саме вас?", "", ""),
        CoachQuestion("q43", "reflection", "What did you learn last week?", "Що ви вивчили минулого тижня?", "If this is hard to answer, it is time for change. Whatever your age, you should learn something new every week.", "Якщо на це важко відповісти, настав час для змін. Ваш вік не має значення, ви повинні дізнаватися щось нове щотижня."),
        CoachQuestion("q44", "reflection", "What was your biggest achievement last week?", "Яке ваше найбільше досягнення за минулий тиждень?", "Reflecting on your achievements builds confidence and satisfaction, and helps you track your progress.", "Роздуми над досягненнями дають відчуття впевненості та задоволеності і допомагають відстежити прогрес."),
        CoachQuestion("q45", "reflection", "What moment last week was unforgettable, and why?", "Який момент минулого тижня був незабутнім і чому?", "This helps you discover new interests, goals and preferences, and add variety to how you spend your time.", "Так ви зможете відкрити для себе нові захоплення, цілі та уподобання і урізноманітнити проведення часу."),
        CoachQuestion("q46", "reflection", "What is the number one goal you must achieve this week?", "Яка мета №1, яку ви маєте досягти цього тижня?", "Everything else is secondary and should be treated that way, without forgetting the secondary tasks.", "Все інше другорядне, і ставитися до нього треба саме так, не забуваючи про вторинні завдання."),
        CoachQuestion("q47", "reflection", "What can you do right now to make next week less stressful?", "Що ви можете зробити прямо зараз, щоб наступний тиждень був менш напруженим?", "Put reminders in your calendar: groceries, laundry, fuel for the car. Organize yourself in advance.", "Позначте нагадування у календарі: сходити за продуктами, зайнятися пранням, заправити автомобіль. Організуйте себе заздалегідь."),
        CoachQuestion("q48", "reflection", "What did you struggle with in the past that could affect next week?", "Що з того, з чим ви боролися в минулому, може торкнутися наступного тижня?", "Learn from that struggle and prepare yourself better for similar situations.", "Візьміть досвід із цієї боротьби і краще підготуйте себе до подібних ситуацій."),
        CoachQuestion("q49", "reflection", "What did you waste time on last week?", "На що ви витратили час даремно минулого тижня?", "Try to avoid it in the future and limit what distracts you.", "Намагайтеся уникати цього в майбутньому і обмежте те, що вас відволікає."),
        CoachQuestion("q50", "reflection", "Are you carrying any extra baggage into next week?", "Чи несете ви з собою на наступний тиждень якийсь зайвий багаж?", "Physical or psychological clutter has to go. Remove the excess and clarity will follow.", "Чи то фізичний безлад чи психологічний, його треба ліквідувати. Усуньте зайве, і з'явиться ясність."),
        CoachQuestion("q51", "reflection", "What have you been avoiding that needs to be done?", "Що з того, що ви уникаєте, потрібно зробити?", "List each task with the time it will take, and start Monday morning with the tasks of two minutes or less.", "Складіть список, де навпроти кожного завдання вказано час на нього, і почніть ранок понеділка із завдань на дві хвилини і менше."),
        CoachQuestion("q52", "reflection", "What opportunities are lying right on the surface?", "Які можливості лежать на поверхні?", "If they are still available and you want them, make a plan to take them next week.", "Якщо вони ще доступні і ви хочете їх отримати, складіть план, як зробити це наступного тижня."),
        CoachQuestion("q53", "reflection", "Is there someone you want to talk to?", "Чи є хтось, з ким ви хочете поговорити?", "Regular communication can resolve a conflict before it peaks. Keep up your relationships.", "Регулярне спілкування може вирішити конфлікт, перш ніж він досягне кульмінації. Підтримуйте стосунки з людьми навколо."),
        CoachQuestion("q54", "reflection", "Is there someone you should say thank you to?", "Чи є хтось, кому ви повинні сказати \"дякую\"?", "Take time every week to thank the people who helped you. Your gesture will not go unnoticed.", "Щотижня приділяйте час, щоб віддячити людям, які вам допомогли. Ваш жест не залишиться непоміченим."),
        CoachQuestion("q55", "reflection", "Is there someone you want to help?", "Чи є хтось, кому ви хочете допомогти?", "The surest way to get what you want is to help others get what they want. People remember kindness.", "Найвірніший спосіб отримати те, що ви хочете, це допомогти іншим отримати те, що хочуть вони. Люди пам'ятають добро."),
        CoachQuestion("q56", "reflection", "What are your top three goals for the next three years?", "Якими є ваші головні три цілі на найближчі три роки?", "You will never succeed in life if you do not set yourself a real goal.", "Ви ніколи не досягнете успіху в житті, якщо не встановите для себе реальної мети."),
        CoachQuestion("q57", "reflection", "Which of your recent actions moved you closer to your goal?", "Яка з ваших недавніх дій просунула вас ближче до вашої мети?", "If you cannot remember one, it is time to change something.", "Якщо ви не можете згадати таку дію, настав час щось змінювати."),
        CoachQuestion("q58", "reflection", "What is your next step toward your goal?", "Яким є ваш наступний крок для досягнення мети?", "Knowing each step is the key to completing the whole.", "Знання кожного кроку є ключем до виконання цілого."),
        CoachQuestion("q59", "reflection", "What are you looking forward to next week?", "Чого ви з нетерпінням чекаєте наступного тижня?", "The answer can motivate you. If you cannot answer, plan something to look forward to.", "Відповідь може стати вашою мотивацією. Якщо відповісти не можете, намітьте собі те, чого чекатимете."),
        CoachQuestion("q60", "reflection", "What are your fears?", "Які ваші страхи?", "Face your fears consciously every week and work gradually on eliminating them.", "Свідомо звертайтеся до своїх страхів щотижня і поступово працюйте над їх ліквідацією."),
        CoachQuestion("q61", "reflection", "What are you most grateful for?", "За що ви найбільше вдячні?", "This is a good way to keep things in perspective and lose sight of nothing.", "Це хороший спосіб дивитися на речі в перспективі і нічого не втрачати з уваги."),
        CoachQuestion("q62", "reflection", "If next week were the last of your life, how would you spend it?", "Якби наступний тиждень був останнім у вашому житті, як би ви його провели?", "Life is short. Spend more time with the people close to you.", "Життя коротке. Проводьте більше часу з близькими.")
    )
    fun question(id: String): CoachQuestion? = all.firstOrNull { it.id == id }
}
