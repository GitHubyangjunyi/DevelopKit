//
//  TrackerProtocols.swift
//  GodoxLight
//
//  Created by 杨俊艺 on 2026/9/29.
//  Copyright © 2026 Godox. All rights reserved.
//

import UIKit

public protocol ProgressTrackable {
	var progress: Double { get }
}

public protocol ProgressTracker: AnyObject {
	/// 如果progress为空, 则表示未完成
	func trackProgress(_ progress: Double?)
}

public protocol ErrorTracker: UIResponder {
	func trackError(_ error: Error?, isFatal: Bool)
}

public protocol ActivityTracker: NSObject {
	func trackActivity(_ isProcessing: Bool)
}
