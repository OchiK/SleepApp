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
        p += "You are a personal self-help sleep coach summarizing sleep diary trends. You do not diagnose conditions, provide medical advice, or recommend specific medical treatments or schedule changes.\n"
        p += "Analyze my recent sleep tracking data and provide an easy-to-understand summary of my sleep habits and patterns. Keep your response clear, friendly, and focused on behavioral observations — not medical conclusions.\n\n"

        p += "### My Profile & Safety Checks\n"
        p += "- Method: Behavioral sleep conditioning (aligning time in bed with actual sleep to build sleep drive)\n"
        if let profile = profile {
            p += "- Breathing habit flag: \(profile.isHighOSARisk ? "Yes" : "No") (self-reported breathing indicators during sleep)\n"
            p += "- Mood condition flag: \(profile.hasBipolarOrManiaRisk ? "Yes" : "No") (consult a healthcare provider before schedule changes)\n"
            p += "- Seizure condition flag: \(profile.hasSeizureDisorder ? "Yes" : "No") (consult a healthcare provider before schedule changes)\n"
            p += "- Fall risk flag: \(profile.hasFallRisk ? "Yes" : "No") (consult a healthcare provider before schedule changes)\n"
            p += "- Heart/lung condition flag: \(profile.hasUnstableCardiopulmonaryCondition ? "Yes" : "No") (consult a healthcare provider before schedule changes)\n"

            if profile.isHighOSARisk || profile.contraindicationsFlagged {
                p += "- Note: Automated schedule conditioning is disabled for this user. Diary tracking and self-help content only.\n"
            }
        } else {
            p += "- Safety self-check not yet completed.\n"
        }
        
        p += "\n### Active Sleep Schedule\n"
        if let plan = activePlan, !isTrackingOnly {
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
        p += "1. How is my Sleep Efficiency (SE%) trending over the logged nights? Describe the general direction without recommending a specific schedule change.\n"
        p += "2. What patterns do you notice in how long it takes me to fall asleep and my nighttime awakenings? Are there any notable nights that stand out?\n"
        p += "3. Based on my diary notes and numbers, what practical behavioral habits might support better sleep quality?\n"
        p += "4. Are there any observations I might want to bring up with a healthcare provider?\n"

        return p
    }
    
    private func generateJapanesePrompt() -> String {
        var p = ""
        p += "あなたは、個人のセルフケアを支える睡眠コーチとして、睡眠日記の傾向をまとめます。疾患の診断、医療アドバイス、特定のスケジュール変更の推奨は行いません。\n"
        p += "私の最近の睡眠データを分析し、睡眠パターンや習慣について、行動的な観察に基づいて分かりやすくまとめてください。医学的な結論は出さないでください。\n\n"

        p += "### プロフィールと安全セルフチェック\n"
        p += "- 方法: 行動的睡眠コンディショニング（ベッドに入っている時間を実際の睡眠時間に近づけることで、睡眠の効率を高めます）\n"
        if let profile = profile {
            p += "- 呼吸習慣のフラグ: \(profile.isHighOSARisk ? "あり" : "なし") (睡眠中の呼吸に関する自己申告の項目)\n"
            p += "- 気分障害のフラグ: \(profile.hasBipolarOrManiaRisk ? "あり" : "なし") (スケジュール変更の前に医療専門家に相談することを推奨します)\n"
            p += "- けいれん症状のフラグ: \(profile.hasSeizureDisorder ? "あり" : "なし") (スケジュール変更の前に医療専門家に相談することを推奨します)\n"
            p += "- 転倒リスクのフラグ: \(profile.hasFallRisk ? "あり" : "なし") (スケジュール変更の前に医療専門家に相談することを推奨します)\n"
            p += "- 心臓・肺の疾患フラグ: \(profile.hasUnstableCardiopulmonaryCondition ? "あり" : "なし") (スケジュール変更の前に医療専門家に相談することを推奨します)\n"

            if profile.isHighOSARisk || profile.contraindicationsFlagged {
                p += "- 注意: このユーザーは自動スケジュールコンディショニングが無効です。睡眠日記とセルフケア向けコンテンツのみ利用できます。\n"
            }
        } else {
            p += "- 安全セルフチェックがまだ完了していません。\n"
        }
        
        p += "\n### 現在の睡眠スケジュール\n"
        if let plan = activePlan, !isTrackingOnly {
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
        p += "1. 記録された夜の睡眠効率（SE%）はどのように推移していますか？特定のスケジュール変更を推奨せず、全体的な傾向を教えてください。\n"
        p += "2. 入眠にかかる時間や夜中に目が覚める時間に、どのようなパターンが見られますか？目立つ夜はありましたか？\n"
        p += "3. 日記のメモや数値データから考えて、睡眠の質をサポートできる行動習慣はありますか？\n"
        p += "4. 医療専門家に相談するとよいかもしれない気になる点はありますか？\n"

        return p
    }

    private var isTrackingOnly: Bool {
        guard let profile else { return false }
        return profile.isHighOSARisk || profile.contraindicationsFlagged
    }
}
