import Foundation

struct AIPromptGenerator {
    let entries: [DiaryEntry]
    let profile: ClinicalProfile?
    let activePlan: CompressionPlan?
    
    private var isJapanese: Bool {
        (Bundle.main.preferredLocalizations.first ?? "en").hasPrefix("ja")
    }
    
    func generatePrompt() -> String {
        return isJapanese ? generateJapanesePrompt() : generateEnglishPrompt()
    }
    
    private func generateEnglishPrompt() -> String {
        var p = ""
        p += "You are an expert sleep coach and clinical AI trained in Cognitive Behavioral Therapy for Insomnia (CBT-I).\n"
        p += "Analyze my recent sleep tracking data and provide an easy-to-understand breakdown of my sleep habits, trends, and progress. Keep your analysis clear, friendly, and free of overly technical medical jargon.\n\n"
        
        p += "### My Profile & Health Checks\n"
        p += "- Therapy: CBT-I (Cognitive Behavioral Therapy for Insomnia - aligning time in bed with actual sleep to build sleep drive)\n"
        if let profile = profile {
            p += "- Potential Sleep Apnea (Breathing Issue) Risk: \(profile.isHighOSARisk ? "High Risk" : "Low Risk") (STOP-BANG Score: \(profile.stopBangScore)/8 - checks for snoring, daytime fatigue, breathing pauses, high blood pressure, etc.)\n"
            p += "- Bipolar/Mania Flag: \(profile.hasBipolarOrManiaRisk ? "Yes" : "No") (requires doctor guidance)\n"
            p += "- Seizure Condition Flag: \(profile.hasSeizureDisorder ? "Yes" : "No") (requires doctor guidance)\n"
            p += "- Fall Risk Flag: \(profile.hasFallRisk ? "Yes" : "No") (requires doctor guidance)\n"
            p += "- Heart/Lung Condition Flag: \(profile.hasUnstableCardiopulmonaryCondition ? "Yes" : "No") (requires doctor guidance)\n"
            
            if profile.isHighOSARisk || profile.contraindicationsFlagged {
                p += "- Note: A minimum sleep window floor of 6 hours (360 minutes) is enforced for my safety.\n"
            }
        } else {
            p += "- Health screening profile not completed yet.\n"
        }
        
        p += "\n### Active Sleep Schedule\n"
        if let plan = activePlan {
            let wakeHour = plan.fixedWakeMinuteOfDay / 60
            let wakeMin = plan.fixedWakeMinuteOfDay % 60
            let wakeStr = String(format: "%02d:%02d", wakeHour, wakeMin)
            
            var bedMinutes = plan.fixedWakeMinuteOfDay - plan.windowMinutes
            if bedMinutes < 0 { bedMinutes += 1440 }
            let bedHour = bedMinutes / 60
            let bedMin = bedMinutes % 60
            let bedStr = String(format: "%02d:%02d", bedHour, bedMin)
            
            let winHours = plan.windowMinutes / 60
            let winMins = plan.windowMinutes % 60
            let winStr = "\(winHours)h \(winMins)m"
            
            p += "- Allowed Bedtime: \(bedStr)\n"
            p += "- Fixed Wake Time: \(wakeStr)\n"
            p += "- Allowed Sleep Opportunity Window: \(winStr) (\(plan.windowMinutes) minutes)\n"
        } else {
            p += "- No active sleep schedule is set yet.\n"
        }
        
        p += "\n### Recent Sleep Logs (Last 14 entries)\n"
        p += "Explanation of terms:\n"
        p += "- TIB (Time in Bed): Total time spent in bed from lying down to getting out.\n"
        p += "- TST (Total Sleep Time): Actual time spent sleeping.\n"
        p += "- Time to Fall Asleep (SOL): Time it took to fall asleep after turning off lights.\n"
        p += "- Night Wakes (WASO): Time spent awake during the night after initially falling asleep.\n"
        p += "- Sleep Efficiency (SE%): Percentage of time in bed spent actually sleeping (calculated as TST / TIB * 100). Target is 90% or higher.\n"
        p += "- Satisfaction: My subjective rating (0 = terrible, 10 = excellent).\n\n"
        
        if entries.isEmpty {
            p += "No sleep log entries recorded yet.\n"
        } else {
            p += "| Date | Bedtime | Out of Bed | Time in Bed (TIB) | Actual Sleep (TST) | Time to Fall Asleep | Night Wakes | Sleep Efficiency (SE%) | Satisfaction | My Notes |\n"
            p += "|---|---|---|---|---|---|---|---|---|---|\n"
            
            let sortedEntries = entries
                .sorted { $0.bedEntryAt < $1.bedEntryAt }
                .suffix(14)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm"
            formatter.timeZone = TimeZone.current
            
            for entry in sortedEntries {
                let dateStr = entry.wakeDayKey
                let bedStr = formatter.string(from: entry.bedEntryAt)
                let wakeStr = formatter.string(from: entry.outOfBedAt)
                
                let tibMinutes = max(1, entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt) / 60)
                let rawSleepMinutes = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt) / 60
                let awakeMinutes = Double(entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes)
                let tstMinutes = max(0, rawSleepMinutes - awakeMinutes)
                let se = (tstMinutes / tibMinutes) * 100
                
                let tibStr = String(format: "%dh %dm", Int(tibMinutes) / 60, Int(tibMinutes) % 60)
                let tstStr = String(format: "%dh %dm", Int(tstMinutes) / 60, Int(tstMinutes) % 60)
                
                let notesClean = entry.notes.replacingOccurrences(of: "\n", with: " ")
                
                p += String(format: "| %@ | %@ | %@ | %@ | %@ | %d min | %d min | %.1f%% | %d/10 | %@ |\n",
                            dateStr, bedStr, wakeStr, tibStr, tstStr,
                            entry.sleepOnsetLatencyMinutes, entry.wakeAfterSleepOnsetMinutes,
                            se, entry.sleepSatisfaction, notesClean)
            }
        }
        
        p += "\n### Analysis Questions\n"
        p += "1. How is my Sleep Efficiency (SE%) trending? (Is it consistently >= 90% meaning my window could be expanded, or < 85% meaning it should be compressed to help me sleep more deeply?)\n"
        p += "2. What are the key patterns in how long it takes me to fall asleep and my nighttime awakenings? Are there specific trigger nights?\n"
        p += "3. In simple terms, should I discuss adjusting my sleep opportunity window (expanding, compressing, or holding) with my doctor at my next review?\n"
        p += "4. What practical, easy behavioral adjustments can I make to improve my sleep hygiene based on my daily notes and numbers?\n"
        
        return p
    }
    
    private func generateJapanesePrompt() -> String {
        var p = ""
        p += "あなたは不眠症の認知行動療法（CBT-I）を専門とする睡眠コーチであり、優秀なAIです。\n"
        p += "私の最近の睡眠データを分析し、睡眠パターン、傾向、進捗状況について、専門用語を避けて分かりやすく解説してください。\n\n"
        
        p += "### プロフィールと健康状態チェック\n"
        p += "- 治療法: CBT-I（不眠症に対する認知行動療法。ベッドに入っている時間を実際の睡眠時間に近づけることで、睡眠の効率を高めます）\n"
        if let profile = profile {
            p += "- 睡眠時無呼吸のリスク: \(profile.isHighOSARisk ? "高リスク" : "低リスク") (STOP-BANGスコア: \(profile.stopBangScore)/8 - いびき、日中の眠気、呼吸停止の指摘、高血圧などのチェック)\n"
            p += "- 双極性障害（躁うつ病）のリスク: \(profile.hasBipolarOrManiaRisk ? "あり" : "なし") (医師の指導が必要な可能性があります)\n"
            p += "- てんかん等のけいれん症状: \(profile.hasSeizureDisorder ? "あり" : "なし") (医師の指導が必要な可能性があります)\n"
            p += "- 転倒のリスク: \(profile.hasFallRisk ? "あり" : "なし") (医師の指導が必要な可能性があります)\n"
            p += "- 心臓や肺の疾患: \(profile.hasUnstableCardiopulmonaryCondition ? "あり" : "なし") (医師の指導が必要な可能性があります)\n"
            
            if profile.isHighOSARisk || profile.contraindicationsFlagged {
                p += "- 注意: 安全のため、ベッドにいる時間（睡眠可能時間）は最低6時間以上に制限されています。\n"
            }
        } else {
            p += "- 健康チェックがまだ完了していません。\n"
        }
        
        p += "\n### 現在の睡眠スケジュール\n"
        if let plan = activePlan {
            let wakeHour = plan.fixedWakeMinuteOfDay / 60
            let wakeMin = plan.fixedWakeMinuteOfDay % 60
            let wakeStr = String(format: "%02d:%02d", wakeHour, wakeMin)
            
            var bedMinutes = plan.fixedWakeMinuteOfDay - plan.windowMinutes
            if bedMinutes < 0 { bedMinutes += 1440 }
            let bedHour = bedMinutes / 60
            let bedMin = bedMinutes % 60
            let bedStr = String(format: "%02d:%02d", bedHour, bedMin)
            
            let winHours = plan.windowMinutes / 60
            let winMins = plan.windowMinutes % 60
            let winStr = "\(winHours)時間 \(winMins)分"
            
            p += "- 就寝時刻: \(bedStr)\n"
            p += "- 起床時刻: \(wakeStr)\n"
            p += "- 設定された睡眠可能時間: \(winStr) (\(plan.windowMinutes)分) (ベッドにいてよい制限時間)\n"
        } else {
            p += "- スケジュールがまだ設定されていません。\n"
        }
        
        p += "\n### 最近の睡眠記録（過去14日分）\n"
        p += "各項目の説明:\n"
        p += "- TIB（就床時間）: ベッドに入ってから出るまでの合計時間。\n"
        p += "- TST（総睡眠時間）: 実際に眠っていた時間。\n"
        p += "- 入眠時間 (SOL): 布団に入ってから実際に眠りにつくまでの時間。\n"
        p += "- 中途覚醒 (WASO): 夜中に目が覚めて起きていた合計時間。\n"
        p += "- 睡眠効率 (SE%): ベッドにいた時間のうち、実際に眠っていた割合（総睡眠時間 ÷ 就床時間 × 100）。90%以上が目標です。\n"
        p += "- 満足度: 睡眠の主観的な満足度（0 = 最悪、10 = 最高）。\n\n"
        
        if entries.isEmpty {
            p += "睡眠記録がまだありません。\n"
        } else {
            p += "| 日付 | 就寝時刻 | 起床時刻 | 就床時間 (TIB) | 実際の睡眠 (TST) | 入眠時間 | 中途覚醒 | 睡眠効率 (SE%) | 満足度 | メモ |\n"
            p += "|---|---|---|---|---|---|---|---|---|---|\n"
            
            let sortedEntries = entries
                .sorted { $0.bedEntryAt < $1.bedEntryAt }
                .suffix(14)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm"
            formatter.timeZone = TimeZone.current
            
            for entry in sortedEntries {
                let dateStr = entry.wakeDayKey
                let bedStr = formatter.string(from: entry.bedEntryAt)
                let wakeStr = formatter.string(from: entry.outOfBedAt)
                
                let tibMinutes = max(1, entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt) / 60)
                let rawSleepMinutes = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt) / 60
                let awakeMinutes = Double(entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes)
                let tstMinutes = max(0, rawSleepMinutes - awakeMinutes)
                let se = (tstMinutes / tibMinutes) * 100
                
                let tibStr = String(format: "%d時間 %d分", Int(tibMinutes) / 60, Int(tibMinutes) % 60)
                let tstStr = String(format: "%d時間 %d分", Int(tstMinutes) / 60, Int(tstMinutes) % 60)
                
                let notesClean = entry.notes.replacingOccurrences(of: "\n", with: " ")
                
                p += String(format: "| %@ | %@ | %@ | %@ | %@ | %d分 | %d分 | %.1f%% | %d/10 | %@ |\n",
                            dateStr, bedStr, wakeStr, tibStr, tstStr,
                            entry.sleepOnsetLatencyMinutes, entry.wakeAfterSleepOnsetMinutes,
                            se, entry.sleepSatisfaction, notesClean)
            }
        }
        
        p += "\n### 分析の質問\n"
        p += "1. 私の睡眠効率（SE%）はどのように推移していますか？（90%以上を維持できていれば睡眠可能時間を延ばす目安、85%未満なら短縮して深く眠る目安、85〜89%は維持の目安です）\n"
        p += "2. 布団に入ってから眠るまでの時間や、夜中に目が覚める時間にどのような傾向が見られますか？\n"
        p += "3. 次回の見直しに向けて、ベッドにいる時間を延ばす、短縮する、あるいは現状維持にするなど、医師に相談すべき方向性について分かりやすく教えてください。\n"
        p += "4. 日記のメモや数値データから考えて、睡眠の質を高めるために今すぐ実践できる具体的なアドバイスはありますか？\n"
        
        return p
    }
}
