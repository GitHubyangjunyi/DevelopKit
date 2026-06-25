//
//  SubviewContaining.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import DevelopFoundation

protocol SubviewContaining {}

extension UIView: SubviewContaining {}

extension SubviewContaining where Self: UIView {
	@MainActor func add<SubView: UIView>(subView: SubView, @ArrayBuilder<NSLayoutConstraint> constraintsBuilder: (SubView) -> [NSLayoutConstraint]) {
		subView.translatesAutoresizingMaskIntoConstraints = false
		addSubview(subView)
		let constraints = constraintsBuilder(subView)
		NSLayoutConstraint.activate(constraints)
	}
}
