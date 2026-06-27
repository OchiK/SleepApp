import SwiftUI
import UIKit

// MARK: - Sleep Dial View

/// Interactive 24-hour circular dial.
/// Midnight is at the top (12 o'clock). Time advances clockwise.
/// Moon handle = lightsOutAt, Sun handle = outOfBedAt.
/// The canvas renders a sleep-opportunity wedge with SOL/WASO gaps drawn inside it.
struct SleepDialView: View {
    @Binding var lightsOutAt: Date
    @Binding var outOfBedAt: Date
    let sleepOnsetLatencyMinutes: Int
    let wakeAfterSleepOnsetMinutes: Int

    private let maxDialDiameter: CGFloat = 280
    private let trackRadius:   CGFloat = 100
    private let trackStroke:   CGFloat = 26

    var body: some View {
        VStack(spacing: 20) {
            GeometryReader { proxy in
                let diameter = min(maxDialDiameter, proxy.size.width)
                dial(diameter: diameter)
                    .frame(width: diameter, height: diameter)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: maxDialDiameter)

            // Time readout row
            HStack(spacing: 0) {
                VStack(spacing: 3) {
                    Image(systemName: "moon.fill")
                        .foregroundStyle(Color.brand)
                        .font(.title3)
                    Text(lightsOutAt.formatted(date: .omitted, time: .shortened))
                        .font(.dataTitle2())
                        .foregroundStyle(Color.onSurface)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("Lights Out")
                        .font(.roundedCaption())
                        .foregroundStyle(Color.seNeutral)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer()
                VStack(spacing: 3) {
                    Image(systemName: "moon.zzz.fill")
                        .foregroundStyle(Color.brand.opacity(0.7))
                        .font(.title3)
                    Text(windowLabel)
                        .font(.dataTitle2())
                        .foregroundStyle(Color.brand)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("Sleep Window")
                        .font(.roundedCaption())
                        .foregroundStyle(Color.seNeutral)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer()
                VStack(spacing: 3) {
                    Image(systemName: "sun.max.fill")
                        .foregroundStyle(Color.brandAction)
                        .font(.title3)
                    Text(outOfBedAt.formatted(date: .omitted, time: .shortened))
                        .font(.dataTitle2())
                        .foregroundStyle(Color.onSurface)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text("Out of Bed")
                        .font(.roundedCaption())
                        .foregroundStyle(Color.seNeutral)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .padding(.horizontal, 8)
        }
    }

    @ViewBuilder
    private func dial(diameter: CGFloat) -> some View {
        let scale = diameter / maxDialDiameter
        let radius = trackRadius * scale
        let stroke = trackStroke * scale

        ZStack {
            DialCanvas(
                lightsOutAt: lightsOutAt,
                outOfBedAt: outOfBedAt,
                solMinutes: sleepOnsetLatencyMinutes,
                wasoMinutes: wakeAfterSleepOnsetMinutes,
                trackRadius: radius,
                trackStroke: stroke
            )
            .frame(width: diameter, height: diameter)

            Text("12A").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                .position(markerPosition(clockDeg: 0, diameter: diameter, radius: radius, stroke: stroke))
            Text("6A").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                .position(markerPosition(clockDeg: 90, diameter: diameter, radius: radius, stroke: stroke))
            Text("12P").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                .position(markerPosition(clockDeg: 180, diameter: diameter, radius: radius, stroke: stroke))
            Text("6P").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                .position(markerPosition(clockDeg: 270, diameter: diameter, radius: radius, stroke: stroke))

            DialHandle(icon: "moon.fill", color: .brand)
                .position(handlePosition(for: lightsOutAt, diameter: diameter, radius: radius))
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("dialSpace"))
                        .onChanged { snap(binding: $lightsOutAt, to: $0.location, diameter: diameter) }
                )

            DialHandle(icon: "sun.max.fill", color: .brandAction)
                .position(handlePosition(for: outOfBedAt, diameter: diameter, radius: radius))
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("dialSpace"))
                        .onChanged { snap(binding: $outOfBedAt, to: $0.location, diameter: diameter) }
                )
        }
        .frame(width: diameter, height: diameter)
        .coordinateSpace(name: "dialSpace")
    }

    // MARK: - Geometry helpers

    /// Converts a Date to clock-face degrees where 0° = midnight (top), advancing clockwise.
    private func clockDeg(for date: Date) -> Double {
        let cal = Calendar.current
        let h = Double(cal.component(.hour, from: date))
        let m = Double(cal.component(.minute, from: date))
        return (h + m / 60.0) / 24.0 * 360.0
    }

    /// Screen angle (degrees) = clockDeg − 90  (rotates so 0° clock → top of screen).
    private func screenDeg(for date: Date) -> Double {
        clockDeg(for: date) - 90
    }

    private func handlePosition(for date: Date, diameter: CGFloat, radius: CGFloat) -> CGPoint {
        let center = CGPoint(x: diameter / 2, y: diameter / 2)
        let rad = screenDeg(for: date) * .pi / 180
        return CGPoint(
            x: center.x + radius * cos(rad),
            y: center.y + radius * sin(rad)
        )
    }

    private func markerPosition(
        clockDeg deg: Double,
        diameter: CGFloat,
        radius: CGFloat,
        stroke: CGFloat
    ) -> CGPoint {
        let center = CGPoint(x: diameter / 2, y: diameter / 2)
        let rad = (deg - 90) * .pi / 180
        let r = radius + stroke / 2 + 14
        return CGPoint(
            x: center.x + r * cos(rad),
            y: center.y + r * sin(rad)
        )
    }

    // MARK: - Drag → time conversion

    private func snap(binding: Binding<Date>, to location: CGPoint, diameter: CGFloat) {
        let center = CGPoint(x: diameter / 2, y: diameter / 2)
        let dx = location.x - center.x
        let dy = location.y - center.y
        var clockRad = atan2(dy, dx) + .pi / 2  // rotate so 0 = top
        if clockRad < 0 { clockRad += 2 * .pi }
        if clockRad >= 2 * .pi { clockRad -= 2 * .pi }

        let rawMinutes = (clockRad / (2 * .pi)) * (24.0 * 60.0)
        let totalMinutes = (Int((rawMinutes / 5.0).rounded()) * 5) % (24 * 60)
        let h = totalMinutes / 60
        let m = totalMinutes % 60

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: binding.wrappedValue)
        comps.hour = h
        comps.minute = m
        if let d = Calendar.current.date(from: comps) {
            if binding.wrappedValue != d {
                binding.wrappedValue = d
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
    }

    // MARK: - Window duration label

    private var windowLabel: String {
        let cal = Calendar.current
        let startM = cal.component(.hour, from: lightsOutAt) * 60
                   + cal.component(.minute, from: lightsOutAt)
        var endM   = cal.component(.hour, from: outOfBedAt)  * 60
                   + cal.component(.minute, from: outOfBedAt)
        if endM <= startM { endM += 24 * 60 }
        let diff = endM - startM
        let h = diff / 60
        let m = diff % 60
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }
}

// MARK: - DialCanvas

private struct DialCanvas: View {
    let lightsOutAt: Date
    let outOfBedAt: Date
    let solMinutes: Int
    let wasoMinutes: Int
    let trackRadius: CGFloat
    let trackStroke: CGFloat

    var body: some View {
        Canvas { ctx, size in
            let c  = CGPoint(x: size.width / 2, y: size.height / 2)
            let r  = trackRadius
            let sw = trackStroke

            // 1. Full-ring background track
            var ring = Path()
            ring.addArc(center: c, radius: r,
                        startAngle: .degrees(-90), endAngle: .degrees(270),
                        clockwise: false)
            ctx.stroke(ring, with: .color(.primaryContainer.opacity(0.4)),
                       style: StrokeStyle(lineWidth: sw))

            // 2. Hour tick marks (major every 6 h, minor every 1 h)
            for hour in 0..<24 {
                let deg    = Double(hour) / 24.0 * 360.0 - 90.0
                let rad    = deg * .pi / 180.0
                let isMaj  = hour % 6 == 0
                let inR    = r - sw / 2 - (isMaj ? 5 : 2)
                let outR   = r + sw / 2 + (isMaj ? 5 : 2)
                var tick   = Path()
                tick.move(to: CGPoint(x: c.x + inR  * cos(rad), y: c.y + inR  * sin(rad)))
                tick.addLine(to: CGPoint(x: c.x + outR * cos(rad), y: c.y + outR * sin(rad)))
                ctx.stroke(tick,
                           with: .color(.seNeutral.opacity(isMaj ? 0.45 : 0.18)),
                           style: StrokeStyle(lineWidth: isMaj ? 2 : 1, lineCap: .round))
            }

            // 3. Compute sleep-window angles (screen degrees, 0° = right)
            let loDeg  = clockDeg(lightsOutAt) - 90          // lights-out screen deg
            var obDeg  = clockDeg(outOfBedAt)  - 90          // out-of-bed screen deg
            if obDeg <= loDeg { obDeg += 360 }               // handle overnight crossing midnight
            let winDeg = obDeg - loDeg                       // total window span

            let requestedSolDeg  = Double(max(0, solMinutes))  / (24.0 * 60.0) * 360.0
            let requestedWasoDeg = Double(max(0, wasoMinutes)) / (24.0 * 60.0) * 360.0
            let solDeg = min(requestedSolDeg, winDeg)
            let remainingDeg = max(0, winDeg - solDeg)
            let wasoDeg = min(requestedWasoDeg, remainingDeg)

            // 4. Muted window arc (total time in bed / sleep opportunity)
            var winArc = Path()
            winArc.addArc(center: c, radius: r,
                          startAngle: .degrees(loDeg), endAngle: .degrees(loDeg + winDeg),
                          clockwise: false)
            ctx.stroke(winArc, with: .color(.brand.opacity(0.18)),
                       style: StrokeStyle(lineWidth: sw))

            // 5. Coloured sleep segments
            let asleepStart = loDeg + solDeg
            let endDeg      = loDeg + winDeg

            if wasoDeg > 0 {
                // WASO centred in the sleep window (after SOL)
                let mid       = (asleepStart + endDeg) / 2
                let wasoStart = mid - wasoDeg / 2
                let wasoEnd   = mid + wasoDeg / 2

                // First sleep segment
                if wasoStart - asleepStart > 1 {
                    var s1 = Path()
                    s1.addArc(center: c, radius: r,
                              startAngle: .degrees(asleepStart), endAngle: .degrees(wasoStart),
                              clockwise: false)
                    ctx.stroke(s1, with: .color(.brand),
                               style: StrokeStyle(lineWidth: sw, lineCap: .round))
                }
                // Second sleep segment
                if endDeg - wasoEnd > 1 {
                    var s2 = Path()
                    s2.addArc(center: c, radius: r,
                              startAngle: .degrees(wasoEnd), endAngle: .degrees(endDeg),
                              clockwise: false)
                    ctx.stroke(s2, with: .color(.brand),
                               style: StrokeStyle(lineWidth: sw, lineCap: .round))
                }
            } else {
                // No WASO — single sleep segment from asleepStart to end
                if endDeg - asleepStart > 1 {
                    var sleep = Path()
                    sleep.addArc(center: c, radius: r,
                                 startAngle: .degrees(asleepStart), endAngle: .degrees(endDeg),
                                 clockwise: false)
                    ctx.stroke(sleep, with: .color(.brand),
                               style: StrokeStyle(lineWidth: sw, lineCap: .round))
                }
            }

            // SOL and WASO remain as visible cutouts in the muted window arc.
        }
    }

    private func clockDeg(_ date: Date) -> Double {
        let cal = Calendar.current
        let h = Double(cal.component(.hour, from: date))
        let m = Double(cal.component(.minute, from: date))
        return (h + m / 60.0) / 24.0 * 360.0
    }
}

// MARK: - DialHandle

private struct DialHandle: View {
    let icon: String
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 44, height: 44)
                .shadow(color: color.opacity(0.45), radius: 6, y: 2)
            Image(systemName: icon)
                .foregroundStyle(.white)
                .font(.system(size: 16, weight: .bold))
        }
    }
}
