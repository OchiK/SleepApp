import Foundation

struct CBTILesson: Identifiable {
    let id: Int
    let symbolName: String
    let title: String
    let summary: String
    let paragraphs: [String]
    let tips: [String]
    let citation: String
}

// MARK: - Curriculum

extension CBTILesson {
    static let curriculum: [CBTILesson] = [lesson1, lesson2, lesson3, lesson4, lesson5]

    static let lesson1 = CBTILesson(
        id: 1,
        symbolName: "brain.head.profile",
        title: "The Sleep Drive",
        summary: "How time awake builds sleep pressure and why naps can weaken it.",
        paragraphs: [
            "Sleep drive is a simple way to describe the homeostatic pressure for sleep. It generally rises while you are awake and falls while you sleep; it is not a precise measure of a single brain chemical.",
            "Spending extra time in bed or napping can reduce the sleep pressure available at bedtime. CBT-I uses a consistent schedule and, when appropriate, a limited sleep window to help sleep become more continuous.",
            "Some tiredness can occur when a sleep window is first tightened. Tiredness does not prove that treatment is working. Report severe sleepiness, and do not drive or perform hazardous tasks while drowsy."
        ],
        tips: [
            "Stay out of bed until your prescribed bedtime.",
            "Avoid naps unless your clinician recommends one for safety.",
            "Report sleepiness that makes daily activities unsafe."
        ],
        citation: "Borbély, A. A. (1982). A two process model of sleep regulation. Human Neurobiology, 1(3), 195–204.\n\nEdinger, J. D., Arnedt, J. T., Bertisch, S. M., Carney, C. E., Harrington, J. J., Lichstein, K. L., Sateia, M. J., Troxel, W. M., Zhou, E. S., Kazmi, U., Heald, J. L., & Martin, J. L. (2021). Behavioral and psychological treatments for chronic insomnia disorder in adults: An American Academy of Sleep Medicine clinical practice guideline. Journal of Clinical Sleep Medicine, 17(2), 255–262. https://doi.org/10.5664/jcsm.8986"
    )

    static let lesson2 = CBTILesson(
        id: 2,
        symbolName: "bed.double.fill",
        title: "Bedtime Association",
        summary: "Training your brain that bed means sleep, not wakefulness.",
        paragraphs: [
            "When you spend long periods awake in bed, the bed can become associated with alertness, frustration, or worry. Stimulus control is an evidence-based CBT-I technique that rebuilds the connection between bed and sleep.",
            "Use the bed only for sleep and intimacy. If you are unable to sleep and are becoming frustrated, leave the bed for a quiet activity in dim light, then return when you feel sleepy.",
            "These instructions must be adapted if getting out of bed creates a fall risk or mobility problem. If you use PAP therapy for sleep apnea, continue using it whenever you sleep and discuss any difficulty with your clinician."
        ],
        tips: [
            "Use your bed only for sleep and sex.",
            "Leave the bed when you cannot sleep and are becoming frustrated.",
            "Return only when you feel sleepy again."
        ],
        citation: "Bootzin, R. R. (1972). Stimulus control treatment for insomnia. Proceedings of the 80th Annual Convention of the American Psychological Association, 7, 395–396.\n\nEdinger, J. D., Arnedt, J. T., Bertisch, S. M., Carney, C. E., Harrington, J. J., Lichstein, K. L., Sateia, M. J., Troxel, W. M., Zhou, E. S., Kazmi, U., Heald, J. L., & Martin, J. L. (2021). Behavioral and psychological treatments for chronic insomnia disorder in adults: An American Academy of Sleep Medicine clinical practice guideline. Journal of Clinical Sleep Medicine, 17(2), 255–262. https://doi.org/10.5664/jcsm.8986"
    )

    static let lesson3 = CBTILesson(
        id: 3,
        symbolName: "chart.line.uptrend.xyaxis",
        title: "The Sleep Window",
        summary: "How a carefully adjusted sleep window can improve sleep continuity.",
        paragraphs: [
            "Sleep restriction therapy is one component of CBT-I. It temporarily limits time in bed so that it more closely matches the amount of sleep recorded in your diary, which can reduce time spent awake in bed.",
            "The app reviews your sleep efficiency and makes small weekly adjustments to the window. The goal is to find enough time for restorative sleep while improving sleep continuity, not to reduce sleep indefinitely.",
            "A tighter window can temporarily increase sleepiness. Treatment may need to be paused or adapted for severe daytime sleepiness, bipolar disorder, uncontrolled seizures, fall risk, shift work, or unstable medical or mental health conditions."
        ],
        tips: [
            "Stick to your prescribed bedtime and wake time, even on weekends.",
            "Do not lengthen or shorten your sleep window on your own.",
            "Use the safety check if sleepiness affects driving or other hazardous tasks."
        ],
        citation: "Edinger, J. D., Arnedt, J. T., Bertisch, S. M., Carney, C. E., Harrington, J. J., Lichstein, K. L., Sateia, M. J., Troxel, W. M., Zhou, E. S., Kazmi, U., Heald, J. L., & Martin, J. L. (2021). Behavioral and psychological treatments for chronic insomnia disorder in adults: An American Academy of Sleep Medicine clinical practice guideline. Journal of Clinical Sleep Medicine, 17(2), 255–262. https://doi.org/10.5664/jcsm.8986\n\nDepartment of Veterans Affairs, & Department of Defense. (2025). VA/DoD clinical practice guideline for the management of chronic insomnia disorder and obstructive sleep apnea. https://www.healthquality.va.gov/guidelines/CD/insomnia/I-OSA-CPG_2025-Guideline_final_20250915.pdf"
    )

    static let lesson4 = CBTILesson(
        id: 4,
        symbolName: "sunrise.fill",
        title: "Waking Up Anchors",
        summary: "How a consistent wake time supports a more regular sleep schedule.",
        paragraphs: [
            "A consistent wake time is a standard part of stimulus control and sleep restriction therapy. Getting up at the planned time every day reduces day-to-day changes in your sleep schedule.",
            "Wake time does not determine an exact melatonin schedule. It supports regular timing for light exposure, activity, meals, and time awake, all of which help your sleep-wake pattern become more predictable.",
            "After a poor night, sleeping late may make the next bedtime harder. Keep the prescribed wake time unless your clinician changes it for safety, shift work, illness, or another medical reason."
        ],
        tips: [
            "Use the same wake time on weekdays and weekends.",
            "Get out of bed when the alarm sounds and begin your daytime routine.",
            "Ask your clinician before changing the schedule after a difficult night."
        ],
        citation: "Edinger, J. D., Arnedt, J. T., Bertisch, S. M., Carney, C. E., Harrington, J. J., Lichstein, K. L., Sateia, M. J., Troxel, W. M., Zhou, E. S., Kazmi, U., Heald, J. L., & Martin, J. L. (2021). Behavioral and psychological treatments for chronic insomnia disorder in adults: An American Academy of Sleep Medicine clinical practice guideline. Journal of Clinical Sleep Medicine, 17(2), 255–262. https://doi.org/10.5664/jcsm.8986\n\nDepartment of Veterans Affairs, & Department of Defense. (2025). VA/DoD clinical practice guideline for the management of chronic insomnia disorder and obstructive sleep apnea. https://www.healthquality.va.gov/guidelines/CD/insomnia/I-OSA-CPG_2025-Guideline_final_20250915.pdf"
    )

    static let lesson5 = CBTILesson(
        id: 5,
        symbolName: "battery.75percent",
        title: "Coping with Fatigue",
        summary: "Managing early-treatment sleepiness without compromising safety.",
        paragraphs: [
            "Sleep restriction and stimulus control can cause a temporary increase in daytime sleepiness, especially early in treatment. The timing and intensity vary, and sleepiness does not prove that the treatment is succeeding.",
            "Do not drive, operate machinery, or perform hazardous tasks when you feel drowsy. If sleepiness becomes severe or interferes with safe daily activities, use the app's safety check and contact your clinician so the plan can be adjusted.",
            "Extra caution is needed with suspected or diagnosed sleep apnea, bipolar disorder, seizure disorders, fall risk, pregnancy, shift work, or unstable medical or mental health symptoms. Safety takes priority over strict adherence to the current window."
        ],
        tips: [
            "Never drive or do hazardous work while drowsy.",
            "Use the app's safety check if sleepiness makes you feel unsafe.",
            "Contact your clinician if sleepiness is severe or keeps getting worse."
        ],
        citation: "Kyle, S. D., Miller, C. B., Rogers, Z., Siriwardena, A. N., MacMahon, K. M., & Espie, C. A. (2014). Sleep restriction therapy for insomnia is associated with reduced objective total sleep time, increased daytime somnolence, and objectively impaired vigilance: Implications for the clinical management of insomnia disorder. Sleep, 37(2), 229–237. https://doi.org/10.5665/sleep.3386\n\nDepartment of Veterans Affairs, & Department of Defense. (2025). VA/DoD clinical practice guideline for the management of chronic insomnia disorder and obstructive sleep apnea. https://www.healthquality.va.gov/guidelines/CD/insomnia/I-OSA-CPG_2025-Guideline_final_20250915.pdf"
    )
}

// MARK: - Progress Store

final class LessonProgressStore: ObservableObject {
    @Published private(set) var completedIDs: Set<Int>

    private static let defaultsKey = "cbti_completed_lesson_ids"

    init() {
        let saved = UserDefaults.standard.array(forKey: Self.defaultsKey) as? [Int] ?? []
        completedIDs = Set(saved)
    }

    func markCompleted(_ id: Int) {
        completedIDs.insert(id)
        UserDefaults.standard.set(Array(completedIDs), forKey: Self.defaultsKey)
    }

    var completedCount: Int { completedIDs.count }

    enum LessonStatus { case completed, nextUp, locked }

    func status(for lesson: CBTILesson) -> LessonStatus {
        if completedIDs.contains(lesson.id) { return .completed }
        let idx = CBTILesson.curriculum.firstIndex(where: { $0.id == lesson.id }) ?? 0
        let precedingAllDone = CBTILesson.curriculum.prefix(idx).allSatisfy { completedIDs.contains($0.id) }
        return precedingAllDone ? .nextUp : .locked
    }
}
