//
//  PaddlePongViewModel.swift
//  YYY Watch App
//
//  Created by Ji Yongchun on 2025/11/9.
//

import Foundation
import Combine
import CoreGraphics
import WatchKit

@MainActor
final class PaddlePongViewModel: ObservableObject {
    @Published private(set) var state: PongState?
    @Published private(set) var arenaSize: CGSize = .zero
    @Published var lastUpdate: Date = .now

    private var timer: Timer?

    func setArena(size: CGSize) {
        arenaSize = size
        if state == nil {
            resetGame()
        }
    }

    func resetGame() {
        guard arenaSize != .zero else { return }
        state = PongState.initial(size: arenaSize)
        startTimer()
    }

    func movePaddle(to value: CGFloat) {
        guard var state else { return }
        let clamped = min(max(value, PongConstants.paddleHeight / 2), arenaSize.height - PongConstants.paddleHeight / 2)
        state.paddleY = clamped
        self.state = state
    }

    func nudgePaddle(by delta: CGFloat) {
        guard let state else { return }
        movePaddle(to: state.paddleY + delta)
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        guard var state else { return }
        guard !state.isGameOver else {
            timer?.invalidate()
            timer = nil
            return
        }

        let dt: CGFloat = 1.0 / 60.0
        let currentSpeed = hypot(state.ballVelocity.dx, state.ballVelocity.dy)
        state.trail.append(TrailPoint(position: state.ballPosition, speed: currentSpeed))
        if state.trail.count > 24 {
            state.trail.removeFirst(state.trail.count - 24)
        }
        state.ballPosition.x += state.ballVelocity.dx * dt
        state.ballPosition.y += state.ballVelocity.dy * dt

        if state.ballPosition.y <= PongConstants.ballSize / 2 || state.ballPosition.y >= arenaSize.height - PongConstants.ballSize / 2 {
            state.ballVelocity.dy *= -1
            WKInterfaceDevice.current().play(.click)
        }

        if state.ballPosition.x >= arenaSize.width - PongConstants.ballSize / 2 - PongConstants.paddleWidth {
            let opponentMinY = state.opponentY - PongConstants.paddleHeight / 2
            let opponentMaxY = state.opponentY + PongConstants.paddleHeight / 2
            if state.ballPosition.y >= opponentMinY && state.ballPosition.y <= opponentMaxY {
                state.ballVelocity.dx = -abs(state.ballVelocity.dx)
                let offset = (state.ballPosition.y - state.opponentY) / (PongConstants.paddleHeight / 2)
                state.ballVelocity.dy += offset * 35
                WKInterfaceDevice.current().play(.start)
            } else {
                state.ballVelocity.dx *= -1
            }
        }

        let targetY = state.ballPosition.y
        let maxOpponentSpeed: CGFloat = 90
        let delta = targetY - state.opponentY
        let clampedDelta = max(min(delta, maxOpponentSpeed * dt), -maxOpponentSpeed * dt)
        state.opponentY = min(max(state.opponentY + clampedDelta, PongConstants.paddleHeight / 2), arenaSize.height - PongConstants.paddleHeight / 2)

        let paddleMinY = state.paddleY - PongConstants.paddleHeight / 2
        let paddleMaxY = state.paddleY + PongConstants.paddleHeight / 2

        if state.ballPosition.x <= PongConstants.paddleWidth + PongConstants.ballSize / 2 {
            if state.ballPosition.y >= paddleMinY && state.ballPosition.y <= paddleMaxY {
                state.ballVelocity.dx = abs(state.ballVelocity.dx) + 8
                let offset = (state.ballPosition.y - state.paddleY) / (PongConstants.paddleHeight / 2)
                state.ballVelocity.dy += offset * 40
                state.score += 1
                WKInterfaceDevice.current().play(.success)
            } else {
                state.lives -= 1
                WKInterfaceDevice.current().play(.failure)
                if state.lives <= 0 {
                    state.isGameOver = true
                }
                state.ballPosition = CGPoint(x: arenaSize.width * 0.4, y: arenaSize.height / 2)
                state.ballVelocity = CGVector(dx: PongConstants.initialSpeed, dy: PongConstants.initialSpeed * 0.3)
                state.trail.removeAll()
            }
        }

        self.state = state
    }
}
