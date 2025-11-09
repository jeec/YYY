//
//  ContentView.swift
//  YYY Watch App
//
//  Created by Ji Yongchun on 2025/11/4.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PaddlePongViewModel()
    @State private var dragStartPaddleY: CGFloat?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Color.black.ignoresSafeArea()

                PongArena(state: viewModel.state)
                    .frame(width: size.width, height: size.height)
                    .contentShape(Rectangle())
                    .onAppear {
                        viewModel.setArena(size: size)
                    }
                    .onChange(of: size) { newSize in
                        viewModel.setArena(size: newSize)
                    }

                VStack {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("分数")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text("\(viewModel.state?.score ?? 0)")
                                .font(.headline)
                                .foregroundStyle(.white)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("生命")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(repeating: "❤️", count: max(viewModel.state?.lives ?? 0, 0)))
                                .font(.caption)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.top, 8)

                    Spacer()

                    if viewModel.state?.isGameOver == true {
                        Button("重新开始") {
                            viewModel.resetGame()
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.bottom, 10)
                    } else {
                        Text("滑动控制球拍")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.bottom, 8)
                    }
                }
            }
            .contentShape(Rectangle())
            .highPriorityGesture(dragGesture)
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if dragStartPaddleY == nil {
                    dragStartPaddleY = viewModel.state?.paddleY
                }
                guard let start = dragStartPaddleY else { return }
                let translation = value.translation
                let dominant = abs(translation.height) >= abs(translation.width) ? translation.height : translation.width
                viewModel.movePaddle(to: start + dominant)
            }
            .onEnded { _ in
                dragStartPaddleY = nil
            }
    }
}

private struct PongArena: View {
    var state: PongState?

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let ballPos = state?.ballPosition ?? CGPoint(x: size.width / 2, y: size.height / 2)
            let paddleY = state?.paddleY ?? size.height / 2
            let opponentY = state?.opponentY ?? size.height / 2

            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.001))

                let trail = state?.trail ?? []
                ForEach(Array(trail.enumerated()), id: \.element.id) { index, point in
                    let progress = Double(index + 1) / Double(max(trail.count, 1))
                    let speedRatio = min(max(point.speed / 300, 0), 1)
                    let hue = 0.08 + 0.12 * progress
                    let brightness = 0.3 + 0.6 * Double(speedRatio)
                    Circle()
                        .fill(Color(hue: hue, saturation: 0.85, brightness: brightness, opacity: 0.15 + progress * 0.6))
                        .frame(width: PongConstants.ballSize * (0.35 + 0.65 * progress), height: PongConstants.ballSize * (0.35 + 0.65 * progress))
                        .position(point.position)
                }

                Circle()
                    .fill(Color.orange)
                    .frame(width: PongConstants.ballSize, height: PongConstants.ballSize)
                    .position(ballPos)

                Rectangle()
                    .fill(Color.green)
                    .frame(width: PongConstants.paddleWidth, height: PongConstants.paddleHeight)
                    .position(x: PongConstants.paddleWidth / 2 + 2, y: paddleY)

                Rectangle()
                    .fill(Color.blue.opacity(0.8))
                    .frame(width: PongConstants.paddleWidth, height: PongConstants.paddleHeight)
                    .position(x: size.width - PongConstants.paddleWidth / 2 - 2, y: opponentY)
            }
        }
    }
}

#Preview {
    ContentView()
}
