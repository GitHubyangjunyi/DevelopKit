//
//  UIButtonExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/12.
//

import UIKit
import ObjectiveC
import DevelopFoundation

public extension UIButton {
	/// 设置按钮的字体
	var titleFont: UIFont? {
		get { titleLabel?.font }
		set {
			guard let font = newValue else { return }
			titleLabel?.font = font
		}
	}
	
	/// 默认图片初始化按钮
	/// - Parameter image: 图片image
	convenience init(image: UIImage?) {
		self.init(frame: .zero)
		setImage(image, for: .normal)
	}
	
	/// 默认初始化按钮
	/// - Parameters:
	///   - title: 标题
	///   - titleColor: 标题颜色
	///   - fontSize: 字体大小
	convenience init(title: String?, titleColor: UIColor = .white) {
		self.init(frame: .zero)
		setTitle(title, for: .normal)
		setTitleColor(titleColor, for: .normal)
		titleLabel?.font = .systemFont(ofSize: 15, weight: .regular)
	}
	
	/// 默认初始化按钮
	/// - Parameters:
	///   - normalImage: 默认图片
	///   - selectedImage: 选中图片
	convenience init(normalImage: UIImage?, selectedImage: UIImage?) {
		self.init(frame: .zero)
		setImage(normalImage, for: .normal)
		setImage(selectedImage, for: .selected)
	}
}

// MARK: -定义按钮相对标签的位置
public extension GD where Base: UIButton {
	
	enum ButtonImagePosition {
		case top
		case bottom
		case left
		case right
	}
	
	/// - Description 设置Button图片的位置
	/// - Parameters:
	///   - style: 图片位置
	///   - spacing: 按钮图片与文字之间的间隔
	@MainActor func imagePosition(style: ButtonImagePosition, spacing: CGFloat) {
		//得到imageView和titleLabel的宽高
		let imageWidth = base.imageView?.frame.size.width
		let imageHeight = base.imageView?.frame.size.height
		var labelWidth: CGFloat = 0.0
		var labelHeight: CGFloat = 0.0
		labelWidth = (base.titleLabel?.intrinsicContentSize.width)!
		labelHeight = (base.titleLabel?.intrinsicContentSize.height)!
		// 初始化imageEdgeInsets和labelEdgeInsets
		var imageEdgeInsets = UIEdgeInsets.zero
		var labelEdgeInsets = UIEdgeInsets.zero
		// 根据style和space得到imageEdgeInsets和labelEdgeInsets的值
		switch style {
		case .top:
			//上 左 下 右
			imageEdgeInsets = UIEdgeInsets(top: -labelHeight-spacing/2, left: 0, bottom: 0, right: -labelWidth)
			labelEdgeInsets = UIEdgeInsets(top: 0, left: -imageWidth!, bottom: -imageHeight!-spacing/2, right: 0)
			break
		case .left:
			imageEdgeInsets = UIEdgeInsets(top: 0, left: -spacing/2, bottom: 0, right: spacing)
			labelEdgeInsets = UIEdgeInsets(top: 0, left: spacing/2, bottom: 0, right: -spacing/2)
			break
		case .bottom:
			imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: -labelHeight-spacing/2, right: -labelWidth)
			labelEdgeInsets = UIEdgeInsets(top: -imageHeight!-spacing/2, left: -imageWidth!, bottom: 0, right: 0)
			break
		case .right:
			imageEdgeInsets = UIEdgeInsets(top: 0, left: labelWidth+spacing/2, bottom: 0, right: -labelWidth-spacing/2)
			labelEdgeInsets = UIEdgeInsets(top: 0, left: -imageWidth!-spacing/2, bottom: 0, right: imageWidth!+spacing/2)
			break
		}
		base.titleEdgeInsets = labelEdgeInsets
		base.imageEdgeInsets = imageEdgeInsets
	}
}

extension UIButton {
	/// 扩大按钮的点击区域
	open override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
		let zqmargin:CGFloat = -5
		let clickArea = bounds.insetBy(dx: zqmargin, dy: zqmargin)
		return clickArea.contains(point)
	}
}

/// 防止按钮连点
public extension UIButton {
	
	private struct AssociatedKeys {
		nonisolated(unsafe) static var eventInterval = "eventInterval"
		nonisolated(unsafe) static var eventUnavailable = "eventUnavailable"
	}
	
	/// 重复点击的时间 属性设置
	var eventInterval: TimeInterval {
		get {
			if let interval = objc_getAssociatedObject(self, &AssociatedKeys.eventInterval) as? TimeInterval {
				return interval
			}
			return 0.3
		}
		set {
			objc_setAssociatedObject(self, &AssociatedKeys.eventInterval, newValue as TimeInterval, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
		}
	}
	
	/// 按钮不可点 属性设置
	private var eventUnavailable: Bool {
		get {
			if let unavailable = objc_getAssociatedObject(self, &AssociatedKeys.eventUnavailable) as? Bool {
				return unavailable
			}
			return false
		}
		set {
			objc_setAssociatedObject(self, &AssociatedKeys.eventUnavailable, newValue as Bool, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
		}
	}
	
	/// 新建初始化方法,在这个方法中实现在运行时方法替换
	class func initializeMethod() {
		
		let selector = #selector(UIButton.sendAction(_:to:for:))
		let newSelector = #selector(new_sendAction(_:to:for:))
		let method: Method = class_getInstanceMethod(UIButton.self, selector)!
		let newMethod: Method = class_getInstanceMethod(UIButton.self, newSelector)!
		if class_addMethod(UIButton.self, selector, method_getImplementation(newMethod), method_getTypeEncoding(newMethod)) {
			class_replaceMethod(UIButton.self, newSelector, method_getImplementation(method), method_getTypeEncoding(method))
		} else {
			method_exchangeImplementations(method, newMethod)
		}
	}
	
	/// 在这个方法中
	@objc private func new_sendAction(_ action: Selector, to target: Any?, for event: UIEvent?) {
		if eventUnavailable == false {
			eventUnavailable = true
			new_sendAction(action, to: target, for: event)
			// 延时
			DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + eventInterval, execute: {
				self.eventUnavailable = false
			})
		}
	}
}
