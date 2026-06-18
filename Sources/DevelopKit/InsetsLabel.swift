//
//  InsetsLabel.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/12.
//

import UIKit
import DevelopUIKit

/// 可以调整内容编剧的Label
open class InsetsLabel: UILabel {
	
	open var textEdgeInsets: UIEdgeInsets = .zero {
		didSet {
			setNeedsDisplay()
			invalidateIntrinsicContentSize()
		}
	}
	
	/// 设置圆角
	open var roundCornersOption: (UIRectCorner, CGFloat)?
	
	// Or, you can override this property.
	open override var preferredMaxLayoutWidth: CGFloat {
		get { super.preferredMaxLayoutWidth }
		set { super.preferredMaxLayoutWidth = newValue }
	}
	
	open override func drawText(in rect: CGRect) {
		if let option = roundCornersOption {
			roundCorners(corners: option.0, cornerRadius: option.1)
		}
		super.drawText(in: rect.inset(by: textEdgeInsets))
	}
}

public extension InsetsLabel {
	/// 重设边距
	/// - Parameter insets: 边距
	/// - Returns: 自身
	func padding(_ insets: UIEdgeInsets) -> Self {
		textEdgeInsets = insets
		return self
	}
}
