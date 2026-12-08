import SwiftUI

// MARK: - DYCustomIcons
//
// 手绘矢量图标：侧边标签栏 4 个 + 底部互动行 4 个，全部用 SwiftUI Shape / Path 代码绘制。
// - 矢量边缘干净，没有抠图的毛刺；不要再用图片素材画这 8 个图标。
// - 每个图标一个 View：`color` 控制颜色，`size` 控制尺寸；`lineWidth` 只对描边图标有效。
// - 尺寸：调用时给同一组的四个图标传同一个 size（建议 28pt），视觉大小即统一。
//   各图标的默认 size 是按参考图实测的尺寸（底部四个：爱心 30、评论 29、星星 28、分享 28）。
// - 加号不在这里：用户要求加号不改，仍用 DouDuoPlusIcon.png 抠图。
// - 消息角标（红点 / 数字 130）不在这里画，仍用现有的 noticeUnread 角标机制。
// - 本文件只定义图标；集成在 DouyinFeedView.swift：侧边 Dock 四个页签用
//   DYHomeIcon/DYFollowingIcon/DYMessageIcon/DYProfileIcon，
//   底部互动行用 DYHeartIcon/DYCommentIcon/DYStarIcon/DYShareIcon。
//   抠图 imageset（TikTokLikeIcon 等）留在工程里做备份。
//
// 用法举例：
//   // 侧边标签栏（竖栏 Dock）：选中白、未选中灰
//   DYHomeIcon(color: isHomeSelected ? .white : .gray, size: 28)
//   DYFollowingIcon(color: isFollowingSelected ? .white : .gray, size: 28)
//   DYMessageIcon(color: isMessageSelected ? .white : .gray, size: 28)
//   DYProfileIcon(color: isProfileSelected ? .white : .gray, size: 28)
//   // 底部互动行（默认白色；点赞后变红、收藏后变黄，和原来一样用 tint 控制）
//   DYHeartIcon(color: liked ? .red : .white, size: 30)
//   DYCommentIcon(color: .white, size: 29)
//   DYStarIcon(color: collected ? .yellow : .white, size: 28)
//   DYShareIcon(color: .white, size: 28)

// MARK: - A1 首页：实心房子（带门洞）
//
// 参考图：白房子，屋顶尖、墙体直，底部中间一道竖门洞（镂空，透出后面的视频）。
// 画法：房子外框 + 门洞子路径，一次偶数填充（eoFill）——门洞是真镂空，不是画上去的深色块。
// 尺寸：默认 28×28。

private struct DYHouseShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // 屋顶 + 墙体（四个角带小圆角）
        let r = w * 0.05
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.02))
        path.addLine(to: CGPoint(x: w * 0.94 - r, y: h * 0.40))
        path.addQuadCurve(to: CGPoint(x: w * 0.94, y: h * 0.40 + r), control: CGPoint(x: w * 0.94, y: h * 0.40))
        path.addLine(to: CGPoint(x: w * 0.94, y: h * 0.98 - r))
        path.addQuadCurve(to: CGPoint(x: w * 0.94 - r, y: h * 0.98), control: CGPoint(x: w * 0.94, y: h * 0.98))
        path.addLine(to: CGPoint(x: w * 0.06 + r, y: h * 0.98))
        path.addQuadCurve(to: CGPoint(x: w * 0.06, y: h * 0.98 - r), control: CGPoint(x: w * 0.06, y: h * 0.98))
        path.addLine(to: CGPoint(x: w * 0.06, y: h * 0.40 + r))
        path.addQuadCurve(to: CGPoint(x: w * 0.06 + r, y: h * 0.40), control: CGPoint(x: w * 0.06, y: h * 0.40))
        path.closeSubpath()
        // 门洞：底部居中，顶部半圆拱；作为子路径加入，偶数填充时变透明孔
        let dw = w * 0.15
        let dh = h * 0.32
        let dx = w * 0.50 - dw / 2
        let dy = h * 0.98 - dh
        var door = Path()
        door.move(to: CGPoint(x: dx, y: h * 0.98))
        door.addLine(to: CGPoint(x: dx, y: dy + dw / 2))
        door.addArc(center: CGPoint(x: w * 0.50, y: dy + dw / 2), radius: dw / 2, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: true)
        door.addLine(to: CGPoint(x: dx + dw, y: h * 0.98))
        door.closeSubpath()
        path.addPath(door)
        return path
    }
}

/// 首页图标：实心房子，`color` 填色（选中传白、未选中传灰）。
struct DYHomeIcon: View {
    var color: Color
    var size: CGFloat = 28

    var body: some View {
        DYHouseShape()
            .fill(style: FillStyle(eoFill: true))
            .foregroundStyle(color)
            .frame(width: size, height: size)
    }
}

// MARK: - A2 关注：两个人轮廓
//
// 参考图：前面一个人（左、大）+ 后面一个人（右、小、半藏在前面的人身后）。
// 每个人 = 圆脑袋 + 肩膀弧线，全是描边，不填充。
// 画法：一个 Shape 里放 4 条子路径（两个圆 + 两条肩膀弧），整形描边。
// 尺寸：默认 28×28。

private struct DYFollowingShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // 前面的人：脑袋 + 肩膀
        path.addArc(center: CGPoint(x: w * 0.30, y: h * 0.32), radius: w * 0.125, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: true)
        path.move(to: CGPoint(x: w * 0.05, y: h * 0.86))
        path.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.86), control: CGPoint(x: w * 0.30, y: h * 0.46))
        // 后面的人：脑袋 + 肩膀（左半边藏在前面的人身后，弧线从中间起笔）
        path.addArc(center: CGPoint(x: w * 0.70, y: h * 0.28), radius: w * 0.105, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: true)
        path.move(to: CGPoint(x: w * 0.57, y: h * 0.82))
        path.addQuadCurve(to: CGPoint(x: w * 0.95, y: h * 0.82), control: CGPoint(x: w * 0.76, y: h * 0.44))
        return path
    }
}

/// 关注图标：两个人轮廓，`color` 描边颜色（选中传白、未选中传灰）。
struct DYFollowingIcon: View {
    var color: Color
    var size: CGFloat = 28
    /// 描边粗细；不传则按 size 的 0.09 取（28pt 时约 2.5pt）。
    var lineWidth: CGFloat? = nil

    var body: some View {
        DYFollowingShape()
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth ?? size * 0.09, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

// MARK: - 气泡外框（A3 消息描边版、B2 评论填充版共用）
//
// 圆角矩形 + 左下角小尾巴。尾巴是路径的一部分，不是另外贴的三角形，描边时底边不会多一条线。

private struct DYBubbleOutline {
    static func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let x0 = w * 0.07
        let y0 = h * 0.07
        let x1 = w * 0.93
        let y1 = h * 0.74
        let r = h * 0.26
        var path = Path()
        path.move(to: CGPoint(x: x0 + r, y: y0))
        path.addLine(to: CGPoint(x: x1 - r, y: y0))
        path.addQuadCurve(to: CGPoint(x: x1, y: y0 + r), control: CGPoint(x: x1, y: y0))
        path.addLine(to: CGPoint(x: x1, y: y1 - r))
        path.addQuadCurve(to: CGPoint(x: x1 - r, y: y1), control: CGPoint(x: x1, y: y1))
        path.addLine(to: CGPoint(x: w * 0.50, y: y1))
        // 尾巴：从底边向左下探出再收回
        path.addQuadCurve(to: CGPoint(x: w * 0.20, y: h * 0.95), control: CGPoint(x: w * 0.36, y: h * 0.90))
        path.addQuadCurve(to: CGPoint(x: w * 0.33, y: y1), control: CGPoint(x: w * 0.24, y: h * 0.88))
        path.addLine(to: CGPoint(x: x0 + r, y: y1))
        path.addQuadCurve(to: CGPoint(x: x0, y: y1 - r), control: CGPoint(x: x0, y: y1))
        path.addLine(to: CGPoint(x: x0, y: y0 + r))
        path.addQuadCurve(to: CGPoint(x: x0 + r, y: y0), control: CGPoint(x: x0, y: y0))
        path.closeSubpath()
        return path
    }
}

private struct DYBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        DYBubbleOutline.path(in: rect)
    }
}

// MARK: - A3 消息：带三个点的气泡轮廓
//
// 参考图：圆角气泡描边，左下小尾巴，中间横排三个实心小点。
// 画法：气泡外框描边 + 三个实心圆点叠在中间（点是填色的，和描边同色）。
// 尺寸：默认 28×28。

/// 消息图标：气泡轮廓 + 三个点，`color` 同时控制描边和点的颜色。
struct DYMessageIcon: View {
    var color: Color
    var size: CGFloat = 28
    /// 描边粗细；不传则按 size 的 0.09 取（28pt 时约 2.5pt）。
    var lineWidth: CGFloat? = nil

    var body: some View {
        ZStack {
            DYBubbleShape()
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth ?? size * 0.09, lineCap: .round, lineJoin: .round))
            HStack(spacing: size * 0.10) {
                ForEach(0..<3) { _ in
                    Circle()
                        .fill(color)
                        .frame(width: size * 0.10, height: size * 0.10)
                }
            }
            // 点排在气泡内部中间：气泡中心约在 0.40 高处，整体中心在 0.50 高处
            .offset(y: -size * 0.10)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - A4 我的：单人轮廓
//
// 参考图：圆脑袋 + 肩膀弧线，描边，不填充。
// 画法：一个圆 + 一条肩膀弧，整形描边。
// 尺寸：默认 28×28。

private struct DYProfileShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.addArc(center: CGPoint(x: w * 0.50, y: h * 0.34), radius: w * 0.155, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: true)
        path.move(to: CGPoint(x: w * 0.13, y: h * 0.90))
        path.addQuadCurve(to: CGPoint(x: w * 0.87, y: h * 0.90), control: CGPoint(x: w * 0.50, y: h * 0.46))
        return path
    }
}

/// 我的图标：单人轮廓，`color` 描边颜色（选中传白、未选中传灰）。
struct DYProfileIcon: View {
    var color: Color
    var size: CGFloat = 28
    /// 描边粗细；不传则按 size 的 0.09 取（28pt 时约 2.5pt）。
    var lineWidth: CGFloat? = nil

    var body: some View {
        DYProfileShape()
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth ?? size * 0.09, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

// MARK: - B1 点赞：实心爱心
//
// 参考图：实心爱心，上宽下尖，两个瓣对称。
// 画法：左右各两段三次贝塞尔曲线拼成一颗心，填充。
// 尺寸：默认 30 宽 × 27 高（按 TikTok 实测）。

private struct DYHeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // 从顶部中间的凹口起笔，逆时针画完
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.34))
        // 左瓣：凹口 → 左缘
        path.addCurve(to: CGPoint(x: w * 0.05, y: h * 0.40),
                      control1: CGPoint(x: w * 0.30, y: h * 0.06),
                      control2: CGPoint(x: w * 0.08, y: h * 0.12))
        // 左侧：左缘 → 底部尖
        path.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.97),
                      control1: CGPoint(x: w * 0.01, y: h * 0.64),
                      control2: CGPoint(x: w * 0.24, y: h * 0.88))
        // 右侧：底部尖 → 右缘
        path.addCurve(to: CGPoint(x: w * 0.95, y: h * 0.40),
                      control1: CGPoint(x: w * 0.76, y: h * 0.88),
                      control2: CGPoint(x: w * 0.99, y: h * 0.64))
        // 右瓣：右缘 → 顶部凹口
        path.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.34),
                      control1: CGPoint(x: w * 0.92, y: h * 0.12),
                      control2: CGPoint(x: w * 0.70, y: h * 0.06))
        path.closeSubpath()
        return path
    }
}

/// 点赞图标：实心爱心，`color` 填色（平时传白，点赞后传红）。
struct DYHeartIcon: View {
    var color: Color
    var size: CGFloat = 30

    var body: some View {
        DYHeartShape()
            .fill(color)
            .frame(width: size, height: size * 0.90)
    }
}

// MARK: - B2 评论：实心气泡（带三个镂空点）
//
// 参考图：实心白气泡，左下小尾巴，中间横排三个点——点是镂空的，透出后面的视频。
// 画法：气泡外框 + 三个小圆子路径，一次偶数填充（eoFill），点变透明孔。
// 尺寸：默认 29×29（按 TikTok 实测）。

private struct DYCommentBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = DYBubbleOutline.path(in: rect)
        let w = rect.width
        let h = rect.height
        // 三个镂空点：偶数填充时变成透明孔
        for cx: CGFloat in [0.34, 0.50, 0.66] {
            var dot = Path()
            dot.addArc(center: CGPoint(x: w * cx, y: h * 0.40), radius: w * 0.05, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: true)
            path.addPath(dot)
        }
        return path
    }
}

/// 评论图标：实心气泡 + 三个镂空点，`color` 填色（平时传白）。
struct DYCommentIcon: View {
    var color: Color
    var size: CGFloat = 29

    var body: some View {
        DYCommentBubbleShape()
            .fill(style: FillStyle(eoFill: true))
            .foregroundStyle(color)
            .frame(width: size, height: size)
    }
}

// MARK: - B3 收藏：实心五角星
//
// 注意：是五角星，不是书签。参考图：五个角微微磨圆的实心白星，一个角朝正上方。
// 画法：10 个顶点（外 5 内 5）连成的星形，顶点用小圆角磨圆。
// 尺寸：默认 28×28（按 TikTok 实测约 28×28）。

private struct DYStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        // 星形视觉中心比几何中心略靠下（顶角比底角伸得远），整体下移一点
        let cx = w * 0.50
        let cy = h * 0.50 + h * 0.03
        let outer = min(w, h) * 0.48
        let inner = outer * 0.45
        var points: [CGPoint] = []
        for i in 0..<10 {
            // 从正上方起笔，每 36° 一个顶点，外内交替
            let angle = -Double.pi / 2 + Double(i) * Double.pi / 5
            let radius = (i % 2 == 0) ? outer : inner
            points.append(CGPoint(x: cx + CGFloat(cos(angle)) * radius,
                                  y: cy + CGFloat(sin(angle)) * radius))
        }
        return roundedPolygon(points: points, cornerRadius: min(w, h) * 0.045)
    }

    /// 折线多边形，顶点磨圆（圆角半径 cornerRadius）。
    private func roundedPolygon(points: [CGPoint], cornerRadius: CGFloat) -> Path {
        var path = Path()
        let n = points.count
        guard n >= 3 else { return path }
        for i in 0..<n {
            let prev = points[(i - 1 + n) % n]
            let curr = points[i]
            let next = points[(i + 1) % n]
            // 从 curr 沿两条边各退 cornerRadius，中间用二次曲线过顶点
            let d1 = unit(from: prev, to: curr)
            let d2 = unit(from: curr, to: next)
            let p1 = CGPoint(x: curr.x - d1.dx * cornerRadius, y: curr.y - d1.dy * cornerRadius)
            let p2 = CGPoint(x: curr.x + d2.dx * cornerRadius, y: curr.y + d2.dy * cornerRadius)
            if i == 0 {
                path.move(to: p1)
            } else {
                path.addLine(to: p1)
            }
            path.addQuadCurve(to: p2, control: curr)
        }
        path.closeSubpath()
        return path
    }

    private func unit(from a: CGPoint, to b: CGPoint) -> CGVector {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let len = max(hypot(dx, dy), 0.0001)
        return CGVector(dx: dx / len, dy: dy / len)
    }
}

/// 收藏图标：实心五角星，`color` 填色（平时传白，收藏后传黄）。
struct DYStarIcon: View {
    var color: Color
    var size: CGFloat = 28

    var body: some View {
        DYStarShape()
            .fill(color)
            .frame(width: size, height: size)
    }
}

// MARK: - B4 分享：右上弯箭头
//
// 参考图：箭杆从左下弯上去，箭头在右上指着右上方，整体实心白。
// 画法：箭杆是一条粗圆头弧线（描边），箭头是一个实心三角形，叠在一起拼成一支箭。
// 尺寸：默认 28 宽 × 27 高（按 TikTok 实测）。

private struct DYShareShaftShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: w * 0.16, y: h * 0.86))
        path.addCurve(to: CGPoint(x: w * 0.68, y: h * 0.30),
                      control1: CGPoint(x: w * 0.13, y: h * 0.44),
                      control2: CGPoint(x: w * 0.38, y: h * 0.20))
        return path
    }
}

private struct DYShareHeadShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        // 箭尖在右上，底边与箭杆方向（右上 45°）垂直
        path.move(to: CGPoint(x: w * 0.95, y: h * 0.05))
        path.addLine(to: CGPoint(x: w * 0.84, y: h * 0.46))
        path.addLine(to: CGPoint(x: w * 0.58, y: h * 0.18))
        path.closeSubpath()
        return path
    }
}

/// 分享图标：右上弯箭头，`color` 同时控制箭杆和箭头的颜色（平时传白）。
struct DYShareIcon: View {
    var color: Color
    var size: CGFloat = 28
    /// 箭杆粗细；不传则按 size 的 0.23 取（28pt 时约 6.5pt）。
    var lineWidth: CGFloat? = nil

    var body: some View {
        ZStack {
            DYShareShaftShape()
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth ?? size * 0.23, lineCap: .round, lineJoin: .round))
            DYShareHeadShape()
                .fill(color)
        }
        .frame(width: size, height: size * 0.96)
    }
}
