import SwiftUI

// 动效改编自 Stringers 开源动效库（https://stringers.io/motion/，
// github.com/komako-workshop/stringers，MIT License，Copyright (c) 2026 stringers.io）。
// 原库每个动效是独立演示 App，这里改成可复用组件接入 DouDuo，参数按原库弹簧手感调。
// 已接入：heart-particle-spray-burst、dynamic-pill-toast-notification、
// music-player-micro-controls（弹性按压）、border-beam-card、aurora-shimmer-text、
// send-paper-plane-micro-flight、blur-scale-modal-dialog、spring-star-rating-micro-pop。

/// heart-particle-spray-burst：点赞红心粒子喷射。trigger 变化时喷一轮小红心。
struct STHeartBurst: View {
    var trigger: Bool
    var tint: Color = .red
    @State private var burst = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if burst > 0 && !reduceMotion {
                ForEach(0..<14, id: \.self) { i in
                    STHeartParticle(index: i, seed: burst, tint: tint)
                }
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, on in
            if on { burst += 1 }
        }
    }
}

private struct STHeartParticle: View {
    let index: Int
    let seed: Int
    let tint: Color
    @State private var flown = false

    private var angle: Double { Double(index) / 14.0 * 2 * .pi + Double(seed % 7) * 0.13 }
    private var distance: CGFloat { 46 + CGFloat((index * 37 + seed * 11) % 40) }
    private var size: CGFloat { 9 + CGFloat((index * 13) % 10) }

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: size))
            .foregroundStyle(tint.opacity(flown ? 0 : 0.95))
            .offset(x: flown ? cos(angle) * distance : 0,
                    y: flown ? sin(angle) * distance - 26 : 0)
            .rotationEffect(.degrees(flown ? Double(index % 5 - 2) * 22 : 0))
            .scaleEffect(flown ? 0.55 : 1.15)
            .onAppear {
                withAnimation(.spring(response: 0.62, dampingFraction: 0.72)
                    .delay(Double(index % 4) * 0.018)) { flown = true }
            }
            .id(seed)
    }
}

/// dynamic-pill-toast-notification：灵动胶囊横幅，弹簧展开 + 高光扫过。
struct STDynamicPillToast: View {
    let text: String
    @State private var gleam: CGFloat = -1.4

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.green)
            Text(text)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background {
            Capsule()
                .fill(.black.opacity(0.72))
                .overlay {
                    Capsule()
                        .fill(LinearGradient(colors: [.clear, .white.opacity(0.28), .clear],
                                             startPoint: UnitPoint(x: gleam, y: 0.5),
                                             endPoint: UnitPoint(x: gleam + 0.55, y: 0.5)))
                        .clipShape(Capsule())
                }
                .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.6))
        }
        .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
        .transition(.scale(scale: 0.55, anchor: .top)
            .combined(with: .opacity)
            .combined(with: .offset(y: -14)))
        .onAppear {
            withAnimation(.easeOut(duration: 0.85).delay(0.12)) { gleam = 1.4 }
        }
    }
}

/// music-player-micro-controls / tactile 按压：按下缩、松开弹簧回弹。
struct STSpringPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.82 : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.52), value: configuration.isPressed)
    }
}

/// spring-star-rating-micro-pop：收藏星星微弹跳。
struct STStarPop: ViewModifier {
    var active: Bool
    @State private var pop = false
    func body(content: Content) -> some View {
        content
            .scaleEffect(pop ? 1.45 : 1)
            .rotationEffect(.degrees(pop ? 18 : 0))
            .onChange(of: active) { _, on in
                guard on else { return }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) { pop = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.6)) { pop = false }
                }
            }
    }
}

/// border-beam-card：流光扫边，给卡片/胶囊加一圈跑动高光边。
struct STBorderBeam: ViewModifier {
    var cornerRadius: CGFloat = 16
    @State private var phase: CGFloat = -1
    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [.clear, .white.opacity(0.75), .cyan.opacity(0.6), .clear],
                                       startPoint: UnitPoint(x: phase, y: 0),
                                       endPoint: UnitPoint(x: phase + 0.6, y: 1)),
                        lineWidth: 1.2)
                    .allowsHitTesting(false)
            }
            .onAppear {
                withAnimation(.linear(duration: 2.6).repeatForever(autoreverses: false)) { phase = 1.6 }
            }
    }
}

/// aurora-shimmer-text：极光流光文字。
struct STAuroraShimmerText: View {
    let text: String
    var font: Font = .headline
    @State private var shift: CGFloat = -1
    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(LinearGradient(
                colors: [.cyan, .purple, .pink, .cyan],
                startPoint: UnitPoint(x: shift, y: 0.5),
                endPoint: UnitPoint(x: shift + 1.2, y: 0.5)))
            .onAppear {
                withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) { shift = 1.2 }
            }
    }
}

/// send-paper-plane-micro-flight：发送时纸飞机起飞，trigger 变化飞一轮。
struct STPaperPlaneFlight: View {
    var trigger: Int
    @State private var flying = false
    var body: some View {
        Image(systemName: "paperplane.fill")
            .foregroundStyle(.white)
            .offset(x: flying ? 34 : 0, y: flying ? -30 : 0)
            .rotationEffect(.degrees(flying ? 24 : 0))
            .opacity(flying ? 0 : 1)
            .onChange(of: trigger) { _, _ in
                flying = false
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { flying = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { flying = false }
            }
    }
}

/// blur-scale-modal-dialog：居中弹窗缩放 + 背景模糊的转场修饰。
struct STBlurScaleModal: ViewModifier {
    var presented: Bool
    func body(content: Content) -> some View {
        content
            .scaleEffect(presented ? 1 : 0.86)
            .opacity(presented ? 1 : 0)
            .blur(radius: presented ? 0 : 6)
            .animation(.spring(response: 0.42, dampingFraction: 0.78), value: presented)
    }
}

extension View {
    func stStarPop(active: Bool) -> some View { modifier(STStarPop(active: active)) }
    func stBorderBeam(cornerRadius: CGFloat = 16) -> some View {
        modifier(STBorderBeam(cornerRadius: cornerRadius))
    }
    func stBlurScaleModal(presented: Bool) -> some View {
        modifier(STBlurScaleModal(presented: presented))
    }
}
