//
//  UIStackViewExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import UIKit
import DevelopFoundation

public extension UIStackView {
	/// 初始化方法
	convenience init(
		axis: NSLayoutConstraint.Axis = .vertical,
		distribution: UIStackView.Distribution = .fill,
		alignment: UIStackView.Alignment = .leading,
		spacing: CGFloat = 0.0,
		@ArrayBuilder<UIView> arrangedSubviews: () -> [UIView] = { [] }
	) {
		self.init(axis: axis, distribution: distribution, alignment: alignment, spacing: spacing, arrangedSubviews: arrangedSubviews())
	}
	
	convenience init(
		axis: NSLayoutConstraint.Axis = .vertical,
		distribution: UIStackView.Distribution = .fill,
		alignment: UIStackView.Alignment = .leading,
		spacing: CGFloat = 0.0,
		arrangedSubviews: UIView...
	) {
		self.init(axis: axis, distribution: distribution, alignment: alignment, spacing: spacing, arrangedSubviews: arrangedSubviews)
	}
	
	convenience init(
		axis: NSLayoutConstraint.Axis = .vertical,
		distribution: UIStackView.Distribution = .fill,
		alignment: UIStackView.Alignment = .leading,
		spacing: CGFloat = 0.0,
		arrangedSubviews: [UIView]
	) {
		self.init(arrangedSubviews: arrangedSubviews)
		self.axis = axis
		self.distribution = distribution
		self.alignment = alignment
		self.spacing = spacing
	}
	
	func reArrange(@ArrayBuilder<UIView> _ arrangedSubviews: () -> [UIView]) {
		reArrange(arrangedSubviews())
	}
	
	func arrange(@ArrayBuilder<UIView> arrangedSubviews: () -> [UIView]) {
		arrange(arrangedSubviews: arrangedSubviews())
	}
	
	func reArrange<T>(_ arrangedSubviews: T...) where T: UIView {
		reArrange(arrangedSubviews)
	}
	
	func reArrange<T>(_ arrangedSubviews: T) where T: Sequence, T.Element: UIView {
		let newViews = Array(arrangedSubviews)
		if self.arrangedSubviews == newViews { return }
		purgeArrangedSubviews()
		arrange(arrangedSubviews: newViews)
	}
	
	func arrange<T>(arrangedSubviews: T) where T: Sequence, T.Element: UIView {
		arrangedSubviews.forEach { subview in
			addArrangedSubview(subview)
		}
	}
	
	/// Remove all of the arranged subviews
	func purgeArrangedSubviews() {
		arrangedSubviews.forEach(purgeArrangedSubview)
	}
	
	/// 清除指定的arrangedSubview
	/// - Parameter view: 指定的arrangedSubview
	func purgeArrangedSubview(_ view: UIView) {
		removeArrangedSubview(view)
		view.removeFromSuperview()
	}
	
	var reArrangedSubviews: [UIView] {
		get { arrangedSubviews }
		set {
			reArrange(newValue)
		}
	}
	
	/// 内部控件边距
	var contentInsets: UIEdgeInsets? {
		get { layoutMargins }
		set {
			guard let insets = newValue else {
				isLayoutMarginsRelativeArrangement = false
				return
			}
			isLayoutMarginsRelativeArrangement = true
			layoutMargins = insets
		}
	}
	
	var horizontalInsets: UIEdgeInsets? {
		get { contentInsets }
		set {
			guard var insets = newValue else { return }
			insets.top = 0
			insets.bottom = 0
			contentInsets = insets
		}
	}
	
	var verticalInsets: UIEdgeInsets? {
		get { contentInsets }
		set {
			guard var insets = newValue else { return }
			insets.left = 0
			insets.right = 0
			contentInsets = insets
		}
	}
}
