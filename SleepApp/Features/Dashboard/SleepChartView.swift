import SwiftUI
import Charts

struct SleepChartView: View {
    let entries: [DiaryEntry]

    private struct NightPoint: Identifiable {
        let id: String
        let dayLabel: String
        let tstHours: Double
        let sePercent: Double
    }

    private var points: [NightPoint] {
        entries
            .filter { DiaryValidation.isValid(entry: $0) }
            .sorted { $0.wakeDayKey < $1.wakeDayKey }
            .map { e in
                let tib = max(1, e.outOfBedAt.timeIntervalSince(e.bedEntryAt) / 60)
                let raw = e.finalAwakeningAt.timeIntervalSince(e.lightsOutAt) / 60
                let tst = max(0, raw - Double(e.sleepOnsetLatencyMinutes + e.wakeAfterSleepOnsetMinutes))
                let se  = (tst / tib) * 100
                return NightPoint(id: e.wakeDayKey, dayLabel: shortLabel(from: e.wakeDayKey),
                                  tstHours: tst / 60, sePercent: se)
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.serifTitle2())
                .foregroundStyle(Color.onSurface)

            if points.isEmpty {
                Text(LocalizedStringKey("No valid diary entries yet."))
                    .font(.roundedSubhead())
                    .foregroundStyle(Color.seNeutral)
                    .frame(maxWidth: .infinity, minHeight: 140)
            } else {
                Chart(points) { pt in
                    BarMark(
                        x: .value("Day", pt.dayLabel),
                        y: .value("TST (hrs)", pt.tstHours)
                    )
                    .foregroundStyle(barGradient(se: pt.sePercent))
                    .cornerRadius(6)

                    RuleMark(y: .value("Target", 7))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 2]))
                        .foregroundStyle(Color.seNeutral.opacity(0.5))
                        .annotation(position: .top, alignment: .leading) {
                            Text("7 h")
                                .font(.roundedCaption2())
                                .foregroundStyle(Color.seNeutral)
                        }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let s = value.as(String.self) {
                                Text(s).font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                            }
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .stride(by: 1)) { value in
                        AxisGridLine()
                            .foregroundStyle(Color.seNeutral.opacity(0.15))
                        AxisValueLabel {
                            if let v = value.as(Double.self) {
                                Text("\(Int(v))h")
                                    .font(.roundedCaption2())
                                    .foregroundStyle(Color.seNeutral)
                            }
                        }
                    }
                }
                .chartYScale(domain: 0...10)
                .frame(height: 180)

                legendRow
            }
        }
    }

    // Saturated at the value edge, fading to clear for a softer baseline.
    private func barGradient(se: Double) -> LinearGradient {
        let top: Color
        if se >= 90 {
            top    = Color.brand
        } else if se >= 85 {
            top    = Color.seWarning
        } else {
            top    = Color.seError
        }
        return LinearGradient(colors: [top, top.opacity(0.06)], startPoint: .top, endPoint: .bottom)
    }

    private var legendRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) { legendItems }
            VStack(alignment: .leading, spacing: 6) { legendItems }
        }
        .font(.roundedCaption2())
        .foregroundStyle(Color.seNeutral)
    }

    @ViewBuilder
    private var legendItems: some View {
        LegendDot(color: Color.brand,     label: "Quality ≥ 90%")
        LegendDot(color: Color.seWarning, label: "Quality 85–89%")
        LegendDot(color: Color.seError,   label: "Quality < 85%")
    }

    private func shortLabel(from key: String) -> String {
        let parts = key.split(separator: "-")
        guard parts.count == 3,
              let m = Int(parts[1]),
              let d = Int(parts[2]) else { return key }
        return "\(m)/\(d)"
    }
}

private struct LegendDot: View {
    let color: Color
    let label: LocalizedStringKey
    var body: some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
        }
    }
}
