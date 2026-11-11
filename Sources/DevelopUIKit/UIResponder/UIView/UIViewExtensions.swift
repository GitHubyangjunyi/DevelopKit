//
//  UIViewExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import UIKit
import DevelopFoundation

extension UIView: GDCompatible { }

public extension UIView {
	/// 添加点击事件
	/// - Parameter action: 点击
	func addTapAction(action: (() -> Void)?) {
		tapAction = action
		isUserInteractionEnabled = true
		let selector = #selector(handleTap)
		let recognizer = UITapGestureRecognizer(target: self, action: selector)
		addGestureRecognizer(recognizer)
	}
	
	typealias Action = (() -> Void)
	
	struct Key { nonisolated(unsafe) static var id = "tapAction" }
	
	var tapAction: Action? {
		get {
			return objc_getAssociatedObject(self, &Key.id) as? Action
		}
		set {
			guard let value = newValue else { return }
			let policy = objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN
			objc_setAssociatedObject(self, &Key.id, value, policy)
		}
	}
	
	@objc func handleTap(sender: UITapGestureRecognizer) {
		tapAction?()
	}
}

// MARK: - 使用UIColor初始化UIView
public extension UIView {
	convenience init(color: UIColor?) {
		self.init(frame: .zero)
		backgroundColor = color
	}
}

// MARK: - 设置backgroundView
extension GD where Base: UIView {
	
	private typealias Associated = UIView.Associated
	
	/// 使用命名空间,避免和UICollectionView,UITableView的属性名冲突
	var backgroundView: UIView? {
		get { getAssociatedObject(base, &Associated.backgroundViewKey) as? UIView }
		nonmutating set {
			backgroundView?.removeFromSuperview()
			setAssociatedObject(base, &Associated.backgroundViewKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
		}
	}
}

public extension UIView {
	enum Associated {
		nonisolated(unsafe) static var shadowViewKey = UUID()
		nonisolated(unsafe) static var backgroundViewKey = UUID()
		nonisolated(unsafe) static var mournFilterViewKey = UUID()
	}
	
	/// 翻转
	/// - Parameter degree: 翻转读数: 一周为360°
	func rotate(_ degree: Int) {
		let angle = (CGFloat.pi / 180.0) * degree.cgFloat
		transform = CGAffineTransform(rotationAngle: angle)
	}
	/// 添加背景色
	/// - Parameter backgroundColor: 背景颜色
	func add(backgroundColor: UIColor) {
		let background = UIView(frame: bounds)
		background.backgroundColor = backgroundColor
		add(backgroundView: background)
	}
	
	/// 添加圆角背景子视图
	/// - Parameters:
	///   - cornerRadius: 圆角
	///   - insets: 缩进
	///   - maskedCorners: 圆角位置
	///   - backgroundColor: 圆角背景色
	func add(cornerRadius: CGFloat, insets: UIEdgeInsets = .zero, maskedCorners: CACornerMask = .allCorners, backgroundColor: UIColor, borderWidth: CGFloat? = nil, borderColor: UIColor? = nil) {
		let bgView = UIView(color: backgroundColor)
		bgView.layer.maskedCorners = maskedCorners
		bgView.layer.cornerRadius = cornerRadius
		if let borderWidth, borderWidth > 0 {
			bgView.layer.borderWidth = borderWidth
			bgView.layer.borderColor = borderColor?.cgColor
		}
		add(backgroundView: bgView, insets: insets)
	}
	
	/// 添加覆盖层
	/// - Parameter overlay: 顶层子视图
	func add(overlay: UIView) {
		add(backgroundView: overlay)
		bringSubviewToFront(overlay)
	}
	
	/// 添加背景子视图
	/// - Parameters:
	///   - backgroundView: 背景子视图
	///   - insets: 缩进边距
	///   - configure: 其他设置
	func add(backgroundView: UIView, insets: UIEdgeInsets = .zero, configure: ((UIView) -> Void)? = nil) {
		/// 按Bounds缩进
		let frame = bounds.inset(by: insets)
		/// 其他配置
		if let configure {
			configure(backgroundView)
		}
		/// 添加背景图
		add(backgroundView: backgroundView, frame: frame)
	}
	
	/// 添加背景子视图
	/// - Parameters:
	///   - backgroundView: 背景子视图
	///   - frame: 背景图位置
	func add(backgroundView: UIView, frame: CGRect) {
		backgroundView.frame = frame
		backgroundView.autoresizingMask = .autoResize
		insertSubview(backgroundView, at: 0)
		gd.backgroundView = backgroundView
	}
}

public extension UIView {
	/// 设置宽高比例 | 如果传入的比例为空则移除之前的约束
	/// - Returns: 自己
	@discardableResult func fix(proportion: CGSize?, priority: UILayoutPriority = .required) -> Self {
		/// 移除已经存在的约束
		let existedConstraints = constraints.filter { constraint in
			guard constraint.relation == .equal else { return false }
			guard constraint.firstAttribute == .width else { return false }
			guard constraint.secondAttribute == .height else { return false }
			return true
		}
		NSLayoutConstraint.deactivate(existedConstraints)
		
		if let proportion {
			/// 开启约束
			translatesAutoresizingMaskIntoConstraints = false
			/// 宽高比例
			let multiplier = proportion.width / proportion.height
			/// 激活约束
			let constraint = widthAnchor.constraint(equalTo: heightAnchor, multiplier: multiplier)
			constraint.priority = priority
			constraint.isActive = true
		}
		return self
	}
	
	/// 固定尺寸
	/// - Returns: 自己
	@discardableResult func fix(size: CGSize) -> Self {
		fix(width: size.width, height: size.height)
	}
	
	/// 固定宽高
	/// - Returns: 自己
	@discardableResult
	func fix(width: CGFloat? = nil, height: CGFloat? = nil) -> Self {
		fix(widthConstraint: width?.constraint, heightConstraint: height?.constraint)
	}
	
	@discardableResult
	func fix(widthConstraint: UILayoutConstraint? = nil, heightConstraint: UILayoutConstraint? = nil) -> Self {
		func deactivateWidthConstraintsIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .equal else { return false }
				guard constraint.firstAttribute == .width else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		func deactivateHeightConstraintsIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .equal else { return false }
				guard constraint.firstAttribute == .height else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		/// 其中一个必须有值
		guard widthConstraint.isValid || heightConstraint.isValid else {
			/// 如果两个参数都无效, 则移除已经存在的约束
			deactivateWidthConstraintsIfNeeded()
			deactivateHeightConstraintsIfNeeded()
			return self
		}
		/// 开始自动布局
		translatesAutoresizingMaskIntoConstraints = false
		/// 约束宽度
		if let widthConstraint {
			/// 移除存在的约束
			deactivateWidthConstraintsIfNeeded()
			/// 激活新的约束
			let constraint = widthAnchor.constraint(equalToConstant: widthConstraint.constant)
			constraint.priority = widthConstraint.priority
			constraint.isActive = true
		}
		/// 约束高度
		if let heightConstraint {
			/// 移除存在的高度约束
			deactivateHeightConstraintsIfNeeded()
			/// 激活新的约束
			let constraint = heightAnchor.constraint(equalToConstant: heightConstraint.constant)
			constraint.priority = heightConstraint.priority
			constraint.isActive = true
		}
		return self
	}
	
	@discardableResult
	func limit(widthRange: ClosedRange<CGFloat>? = nil, heightRange: ClosedRange<CGFloat>? = nil) -> Self {
		limit(minWidth: widthRange?.lowerBound,
			  maxWidth: widthRange?.upperBound,
			  minHeight: heightRange?.lowerBound,
			  maxHeight: heightRange?.upperBound)
	}
	
	@discardableResult
	func limit(minWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, maxHeight: CGFloat? = nil) -> Self {
		limit(minWidth: minWidth?.constraint,
			  maxWidth: maxWidth?.constraint,
			  minHeight: minHeight?.constraint,
			  maxHeight: maxHeight?.constraint)
	}
	
	@discardableResult
	func limit(minWidth: UILayoutConstraint? = nil, maxWidth: UILayoutConstraint? = nil, minHeight: UILayoutConstraint? = nil, maxHeight: UILayoutConstraint? = nil) -> Self {
		func deactivateMinWidthConstraintIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .greaterThanOrEqual else { return false }
				guard constraint.firstAttribute == .width else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		func deactivateMaxWidthConstraintIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .lessThanOrEqual else { return false }
				guard constraint.firstAttribute == .width else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		func deactivateMinHeightConstraintIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .greaterThanOrEqual else { return false }
				guard constraint.firstAttribute == .height else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		func deactivateMaxHeightConstraintIfNeeded() {
			let existedConstraints = constraints.filter { constraint in
				guard constraint.relation == .lessThanOrEqual else { return false }
				guard constraint.firstAttribute == .height else { return false }
				guard constraint.secondAttribute == .notAnAttribute else { return false }
				return true
			}
			if existedConstraints.isEmpty { return }
			NSLayoutConstraint.deactivate(existedConstraints)
		}
		
		/// 先移除已经存在的约束
		deactivateMinWidthConstraintIfNeeded()
		deactivateMaxWidthConstraintIfNeeded()
		deactivateMinHeightConstraintIfNeeded()
		deactivateMaxHeightConstraintIfNeeded()
		/// 开始约束
		translatesAutoresizingMaskIntoConstraints = false
		/// 最小宽度
		if let minWidth {
			/// 激活新的约束
			let constraint = widthAnchor.constraint(greaterThanOrEqualToConstant: minWidth.constant)
			constraint.priority = minWidth.priority
			constraint.isActive = true
		}
		/// 最大宽度
		if let maxWidth {
			/// 激活新的约束
			let constraint = widthAnchor.constraint(lessThanOrEqualToConstant: maxWidth.constant)
			constraint.priority = maxWidth.priority
			constraint.isActive = true
		}
		/// 最小高度
		if let minHeight {
			/// 激活新的约束
			let constraint = heightAnchor.constraint(greaterThanOrEqualToConstant: minHeight.constant)
			constraint.priority = minHeight.priority
			constraint.isActive = true
		}
		/// 最大高度
		if let maxHeight {
			/// 激活新的约束
			let constraint = heightAnchor.constraint(lessThanOrEqualToConstant: maxHeight.constant)
			constraint.priority = maxHeight.priority
			constraint.isActive = true
		}
		return self
	}
	
	/// 添加子视图(可变参数)
	/// - Parameter subviews: 子视图序列
	func addSubviews(_ subviews: UIView...) {
		addSubviews(subviews)
	}
	
	/// 添加子视图集合
	/// - Parameter subviews: UIView集合
	func addSubviews<T>(_ subviews: T) where T: Sequence, T.Element: UIView {
		subviews.forEach { subview in
			addSubview(subview)
		}
	}
	
	func superview(where predicate: (UIView) -> Bool) -> UIView? {
		superview(UIView.self, where: predicate)
	}
	
	/// 找到符合条件的父视图
	/// - Parameter predicate: 判断父视图是否合规的判决条件
	/// - Returns: 满足条件的父视图
	func superview<SuperView: UIView>(_ type: SuperView.Type, where predicate: (SuperView) -> Bool) -> SuperView? {
		var targetSuperview: SuperView?
		var nextResponder = next
		while let unwrapResponder = nextResponder {
			if let nextSuperview = unwrapResponder as? SuperView {
				if predicate(nextSuperview) {
					targetSuperview = nextSuperview
					break
				}
			}
			nextResponder = unwrapResponder.next
		}
		return targetSuperview
	}
	
	/// 获取父视图
	/// - Parameter type: 父视图类型
	/// - Returns: 有效的父视图
	func superview<SuperView: UIView>(_ type: SuperView.Type) -> SuperView? {
		/// 确保有父视图
		guard let validSuperview = superview else { return nil }
		/// 转换成指定类型的父视图
		guard let matchedSuperview = validSuperview as? SuperView else {
			/// 如果转换失败则查找父视图的parentSuperView
			return validSuperview.superview(SuperView.self)
		}
		return matchedSuperview
	}
	
	// MARK: - 圆角 + 阴影
	final class _UIShadowView: UIView { }
	var shadowView: _UIShadowView {
		guard let shadow = getAssociatedObject(self, &Associated.shadowViewKey) as? _UIShadowView else {
			let shadow = _UIShadowView(frame: bounds)
			shadow.isUserInteractionEnabled = false
			shadow.backgroundColor = .clear
			shadow.layer.masksToBounds = false
			shadow.layer.shouldRasterize = true
			shadow.layer.rasterizationScale = UIScreen.main.scale
			shadow.autoresizingMask = [
				.flexibleWidth,
				.flexibleHeight
			]
			setAssociatedObject(self, &Associated.shadowViewKey, shadow, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
			return shadow
		}
		return shadow
	}
	
	/// 为视图添加圆角和阴影 | 只在frame确定的时候才能调用此方法
	/// - Parameters:
	///   - corners: 圆角效果施加的角
	///   - cornerRadius: 圆角大小
	///   - shadowColor: 阴影颜色: 不为空才添加阴影
	///   - shadowOffsetX: 阴影偏移X
	///   - shadowOffsetY: 阴影偏移Y
	///   - shadowRadius: 阴影大小
	///   - shadowOpacity: 阴影透明度
	///   - shadowExpansion: 阴影扩大值:大于零扩大; 小于零收缩; 0:默认值
	func roundCorners(corners: UIRectCorner = .allCorners,
					  cornerRadius: CGFloat = 0.0,
					  withShadowColor shadowColor: UIColor? = nil,
					  shadowOffset: (x: Double, y: Double) = (0, 0),
					  shadowRadius: CGFloat = 0,
					  shadowOpacity: Float = 0,
					  shadowExpansion: CGFloat = 0) {
		// 圆角
		var bezier = UIBezierPath(
			roundedRect: bounds,
			byRoundingCorners: corners,
			cornerRadii: CGSize(width:cornerRadius, height:cornerRadius)
		)
		if cornerRadius > 0 {
			// 未设置阴影的时候尝试使用iOS 11的API设置圆角
			if #available(iOS 11.0, *), shadowColor == nil {
				// 这个方法在UITableViewCell外部调用时 Section的最后一个Cell不起作用,不清楚为啥
				layer.masksToBounds = true
				layer.cornerRadius = cornerRadius
				layer.maskedCorners = corners.caCornerMask
			} else {
				let shape = CAShapeLayer()
				shape.path = bezier.cgPath
				layer.mask = shape
			}
		} else {
			if #available(iOS 11.0, *), shadowColor == nil {
				// 这个方法在UITableViewCell外部调用时 Section的最后一个Cell不起作用,不清楚为啥
				layer.masksToBounds = false
				layer.cornerRadius = cornerRadius
				layer.maskedCorners = corners.caCornerMask
			} else {
				layer.mask = nil
			}
		}
		
		// 阴影
		if let shadowColor = shadowColor {
			// 调整阴影View的frame
			shadowView.frame = frame
			// 设置阴影属性
			shadowView.layer.shadowColor = shadowColor.cgColor
			shadowView.layer.shadowOffset = CGSize(width: shadowOffset.x, height: shadowOffset.y)
			shadowView.layer.shadowRadius = shadowRadius
			shadowView.layer.shadowOpacity = shadowOpacity
			// 设置阴影形状
			if shadowExpansion != 0 {
				let insets = UIEdgeInsets(
					top: -shadowExpansion,
					left: -shadowExpansion,
					bottom: -shadowExpansion,
					right: -shadowExpansion
				)
				bezier = UIBezierPath(
					roundedRect: bounds.inset(by: insets),
					byRoundingCorners: corners,
					cornerRadii: CGSize(width:cornerRadius, height:cornerRadius)
				)
			}
			shadowView.layer.shadowPath = bezier.cgPath
			if let superView = superview {
				superView.insertSubview(shadowView, belowSubview: self)
			}
		}
	}
}

// MARK: - 其他
public extension UIView.AutoresizingMask {
	/// 自动根据初始的frame调整尺寸
	static var autoResize: UIView.AutoresizingMask {
		[.flexibleWidth, .flexibleHeight]
	}
}

/// 隐藏键盘
@MainActor
func dismissKeyboard() {
	/// to: 指定参数为nil, 此方法会将Action发送给当前的第一响应者, 从而达到隐藏键盘的效果
	UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

func getAssociatedObject<T>(_ object: Any, _ key: inout T) -> Any? {
	objc_getAssociatedObject(object, &key)
}

func setAssociatedObject<T>(_ object: Any, _ key: inout T, _ value: Any?, _ policy: objc_AssociationPolicy) {
	objc_setAssociatedObject(object, &key, value, policy)
}

public extension GD where Base: UIView {
	/// 移除所有子View，可选择性忽略指定tag的子View
	/// - Parameter tag: 需要忽略的子View的tag（传nil则移除所有）
	@MainActor
	func removeAllSubviews(ignore tag: Int? = nil) {
		base.subviews
			.filter { $0.tag != tag }  // 过滤掉需要忽略的View
			.forEach { $0.removeFromSuperview() }
	}
	
	/// 获取特定位置的颜色
	/// - parameter at: 位置
	/// - returns: 颜色
	@MainActor
	func pickColor(at position: CGPoint) -> UIColor? {
		// 用来存放目标像素值
		var pixel = [UInt8](repeatElement(0, count: 4))
		// 颜色空间为 RGB，这决定了输出颜色的编码是 RGB 还是其他（比如 YUV）
		let colorSpace = CGColorSpaceCreateDeviceRGB()
		// 设置位图颜色分布为 RGBA
		let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
		guard let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: colorSpace, bitmapInfo: bitmapInfo) else {
			return nil
		}
		// 设置 context 原点偏移为目标位置所有坐标
		context.translateBy(x: -position.x, y: -position.y)
		// 将图像渲染到 context 中
		base.layer.render(in: context)
		
		return UIColor(red: CGFloat(pixel[0]) / 255.0,
					   green: CGFloat(pixel[1]) / 255.0,
					   blue: CGFloat(pixel[2]) / 255.0,
					   alpha: CGFloat(pixel[3]) / 255.0)
	}
	
	/**
	 *  将图层旋转radian弧度
	 *
	 *  @param radian 旋转的弧度
	 */
	@MainActor
	func rotate(by radian: CGFloat) {
		var transform = base.layer.affineTransform()
		transform = transform.rotated(by: radian)
		base.layer.setAffineTransform(transform)
	}
}

//MARK: -- 方便加载 nib 文件
public extension UIView {
	class func fromNib<T: UIView>(_ bundleId: String? = nil) -> T {
		let className: String = self.className
		if bundleId != nil {
			let bundle = Bundle(identifier: bundleId!)
			return UINib.init(nibName: className, bundle: bundle).instantiate(withOwner: self, options: nil).last as! T
		}
		let v: T? = UINib.init(nibName: className, bundle: nil).instantiate(withOwner: self, options: nil).last as? T
		if v != nil {
			return v!
		}
		return T()
	}
}


// MARK: - 设置圆角、边框、阴影
public extension GD where Base: UIView {
	@MainActor @discardableResult
	func setCornerRadius(_ radius: CGFloat) -> Base {
		base.clipsToBounds = true
		base.layer.cornerRadius = radius
		return base
	}
	
	@MainActor @discardableResult
	func setBorderColor(_ color: UIColor)-> Base {
		base.layer.borderColor = color.cgColor
		return base
	}
	
	@MainActor @discardableResult
	func setBorderWidth(_ width: CGFloat)-> Base {
		base.layer.borderWidth = width
		return base
	}
	
	/// 快捷设置圆角、边框宽度、边框颜色
	/// - Parameters:
	///   - cornerRadius: 圆角
	///   - borderWidth: 宽度
	///   - borderColor: 颜色
	@MainActor
	func setCornerRadius(cornerRadius: CGFloat, borderWidth: CGFloat, borderColor: UIColor) {
		setCornerRadius(cornerRadius)
		setBorderWidth(borderWidth)
		setBorderColor(borderColor)
	}
}

public extension UIView {
	/// 将某个view 转换成图像
	var toImage: UIImage? {
		UIGraphicsBeginImageContextWithOptions(bounds.size, false, UIScreen.main.scale)
		layer.render(in: UIGraphicsGetCurrentContext()!)
		let image = UIGraphicsGetImageFromCurrentImageContext()
		UIGraphicsEndImageContext()
		return image
	}
}

public extension UIView {
	/// 指定圆角
	@discardableResult
	func roundedCorner(radius: CGFloat, roundingCorners: UIRectCorner, rect: CGRect) -> CGPath? {
		let maskLayer = CAShapeLayer()
		
		let path = UIBezierPath()
		
		if roundingCorners.contains(.topLeft) {
			path.move(to: CGPoint(x: rect.minX, y: rect.minY + radius))
			path.addArc(withCenter: CGPoint(x: rect.minX + radius, y: rect.minY + radius),
						radius: radius,
						startAngle: CGFloat.pi,
						endAngle: CGFloat.pi * 1.5,
						clockwise: true)
		} else {
			path.move(to: CGPoint(x: rect.minX, y: rect.minY))
		}
		
		if roundingCorners.contains(.topRight) {
			path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
			path.addArc(withCenter: CGPoint(x: rect.maxX - radius, y: rect.minY + radius),
						radius: radius,
						startAngle: CGFloat.pi * 1.5,
						endAngle: 0,
						clockwise: true)
		} else {
			path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
		}
		
		if roundingCorners.contains(.bottomRight) {
			path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
			path.addArc(withCenter: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius),
						radius: radius,
						startAngle: 0,
						endAngle: CGFloat.pi/2,
						clockwise: true)
		} else {
			path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
		}
		
		if roundingCorners.contains(.bottomLeft) {
			path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
			path.addArc(withCenter: CGPoint(x: rect.minX + radius, y: rect.maxY - radius),
						radius: radius,
						startAngle: CGFloat.pi/2,
						endAngle: CGFloat.pi,
						clockwise: true)
		} else {
			path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
		}
		
		path.close()
		
		maskLayer.path = path.cgPath
		layer.mask = maskLayer
		layer.masksToBounds = true
		
		return path.cgPath
	}
	
	func addCorner(conrners: UIRectCorner , radius: CGFloat) {
		let maskPath = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: conrners, cornerRadii: CGSize(width: radius, height: radius))
		let maskLayer = CAShapeLayer()
		maskLayer.frame = self.bounds
		maskLayer.path = maskPath.cgPath
		self.layer.mask = maskLayer
	}
}

public extension UIView {
	/// 添加子视图(通过@ArrayBuilder创建)
	/// - Parameter builder: 子视图构建方法
	func addSubviews(@ArrayBuilder<UIView> builder: () -> [UIView]) {
		let subviews = builder()
		addSubviews(subviews)
	}
}
