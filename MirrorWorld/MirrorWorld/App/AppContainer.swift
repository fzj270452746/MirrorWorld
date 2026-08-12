import Foundation

final class AppContainer {
    let levels: LevelRepository
    let save: SaveManager
    let achievements: AchievementManager
    let audio: ProceduralAudioEngine
    let dailyChallenges: DailyChallengeService
    let insights: ProgressInsights

    init() {
        levels = LevelRepository()
        save = SaveManager()
        achievements = AchievementManager()
        audio = ProceduralAudioEngine()
        dailyChallenges = DailyChallengeService()
        insights = ProgressInsights()
        try? levels.load()
    }
}
