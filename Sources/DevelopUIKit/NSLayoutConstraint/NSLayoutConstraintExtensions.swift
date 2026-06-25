//
//  NSLayoutConstraintExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import DevelopFoundation

protocol ConstraintGroup {
	var constraints: [NSLayoutConstraint] { get }
}

extension NSLayoutConstraint: @preconcurrency ConstraintGroup {
	var constraints: [NSLayoutConstraint] { [self] }
}

extension Array: ConstraintGroup where Element == NSLayoutConstraint {
	var constraints: [NSLayoutConstraint] { self }
}

extension NSLayoutConstraint {
	static func activate(@ArrayBuilder<NSLayoutConstraint> constraintsBuilder: () -> [NSLayoutConstraint]) {
		let constraints = constraintsBuilder()
		activate(constraints)
	}
}
