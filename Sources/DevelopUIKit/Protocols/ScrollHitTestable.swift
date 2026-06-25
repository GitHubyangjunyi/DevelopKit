//
//  ScrollHitTestable.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit

// MARK: - 该协议的作用控制滚动 enabled 状态的目标视图 在hitTest方法过滤滑动避免冲突
public protocol ScrollHitTestable: UIView { }
