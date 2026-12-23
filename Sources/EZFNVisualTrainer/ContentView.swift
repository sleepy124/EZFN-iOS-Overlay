import SwiftUI

struct ContentView: View {
    @State private var showFOV = true
    @State private var showCrosshair = true
    @State private var fovRadius: Double = 105
    @State private var score = 0
    @State private var target = CGPoint(x: 0.5, y: 0.45)
    @State private var attempts = 0

    private let crimson = Color(red: 0.95, green: 0.12, blue: 0.22)
    private var accuracy: Int {
        guard attempts > 0 else { return 0 }
        return Int((Double(score) / Double(attempts) * 100).rounded())
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.035, blue: 0.05).ignoresSafeArea()

            VStack(spacing: 16) {
                header

                GeometryReader { proxy in
                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.035))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.08)))

                        if showFOV {
                            Circle()
                                .stroke(crimson.opacity(0.9), lineWidth: 2)
                                .frame(width: fovRadius * 2, height: fovRadius * 2)
                        }

                        if showCrosshair {
                            Crosshair()
                                .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                .frame(width: 28, height: 28)
                        }

                        Circle()
                            .fill(crimson)
                            .frame(width: 25, height: 25)
                            .overlay(Circle().stroke(.white.opacity(0.85), lineWidth: 1.5))
                            .position(x: target.x * proxy.size.width, y: target.y * proxy.size.height)

                        VStack {
                            Spacer()
                            Text("OFFLINE PRACTICE • TAP THE TARGET")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.45))
                                .padding(.bottom, 12)
                        }
                        .allowsHitTesting(false)
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .contentShape(RoundedRectangle(cornerRadius: 18))
                    .gesture(SpatialTapGesture().onEnded { value in
                        attempts += 1
                        let targetX = target.x * proxy.size.width
                        let targetY = target.y * proxy.size.height
                        let distance = hypot(value.location.x - targetX, value.location.y - targetY)
                        if distance <= 24 {
                            score += 1
                        }
                        moveTarget()
                    })
                    .clipped()
                }
                .frame(minHeight: 230)

                controls
                stats
                Spacer(minLength: 0)
                Text("Standalone visual trainer • does not interact with Fortnite")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(18)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("EZFN")
                    .font(.system(size: 25, weight: .black, design: .rounded))
                    .foregroundStyle(crimson)
                Text("VISUAL TRAINER")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Text("12.61")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(crimson.opacity(0.15), in: Capsule())
                .foregroundStyle(crimson)
        }
    }

    private var controls: some View {
        VStack(spacing: 14) {
            Toggle("FOV circle", isOn: $showFOV).tint(crimson)
            Toggle("Crosshair", isOn: $showCrosshair).tint(crimson)
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text("FOV SIZE")
                    Spacer()
                    Text("\(Int(fovRadius))")
                        .monospacedDigit()
                        .foregroundStyle(crimson)
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                Slider(value: $fovRadius, in: 40...160).tint(crimson)
            }
        }
        .font(.system(size: 14, weight: .medium))
        .padding(16)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(crimson.opacity(0.35)))
    }

    private var stats: some View {
        VStack(spacing: 9) {
            HStack(spacing: 10) {
                stat("HITS", value: "\(score)")
                stat("ATTEMPTS", value: "\(attempts)")
                stat("ACCURACY", value: "\(accuracy)%")
            }
            HStack(spacing: 10) {
                Button("NEW TARGET") { moveTarget() }
                    .frame(maxWidth: .infinity)
                    .background(crimson, in: RoundedRectangle(cornerRadius: 10))
                Button("RESET STATS") {
                    score = 0
                    attempts = 0
                    moveTarget()
                }
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
            }
            .font(.system(size: 10, weight: .heavy, design: .monospaced))
            .foregroundStyle(.white)
            .frame(height: 40)
        }
    }

    private func stat(_ title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.45))
            Text(value).font(.system(size: 18, weight: .black, design: .rounded)).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 12))
    }

    private func moveTarget() {
        target = CGPoint(x: Double.random(in: 0.12...0.88), y: Double.random(in: 0.15...0.82))
    }
}

private struct Crosshair: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midX = rect.midX
        let midY = rect.midY
        path.move(to: CGPoint(x: midX - 10, y: midY))
        path.addLine(to: CGPoint(x: midX - 3, y: midY))
        path.move(to: CGPoint(x: midX + 3, y: midY))
        path.addLine(to: CGPoint(x: midX + 10, y: midY))
        path.move(to: CGPoint(x: midX, y: midY - 10))
        path.addLine(to: CGPoint(x: midX, y: midY - 3))
        path.move(to: CGPoint(x: midX, y: midY + 3))
        path.addLine(to: CGPoint(x: midX, y: midY + 10))
        return path
    }
}
