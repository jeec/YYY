//
//  PaddlePongModel.swift
//  YYY Watch App
//
//  Created by Ji Yongchun on 2025/11/9.
//

import Foundation
import CoreGraphics

struct PongState {
    var ballPosition: CGPoint
    var ballVelocity: CGVector
    var paddleY: CGFloat
    var opponentY: CGFloat
    var score: Int
    var lives: Int
    var isGameOver: Bool
    var trail: [TrailPoint]
}

struct TrailPoint: Identifiable {
    let id = UUID()
    let position: CGPoint
    let speed: CGFloat
}

enum PongConstants {
    static let paddleHeight: CGFloat = 50
    static let paddleWidth: CGFloat = 6
    static let ballSize: CGFloat = 10
    static let initialSpeed: CGFloat = 120
    static let maxLives = 3
}

extension PongState {
    static func initial(size: CGSize) -> PongState {
        PongState(
            ballPosition: CGPoint(x: size.width * 0.3, y: size.height / 2),
            ballVelocity: CGVector(dx: PongConstants.initialSpeed, dy: PongConstants.initialSpeed * 0.3),
            paddleY: size.height / 2,
            opponentY: size.height / 2,
            score: 0,
            lives: PongConstants.maxLives,
            isGameOver: false,
            trail: []
        )
    }
}
