//
//  VariablePropertyWrapper.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import RxSwift
import RxCocoa

//MARK: - 方便使用RxSwift定义属性
@propertyWrapper
public class Variable<Wrapped>: ObservableType {
	/// ObservableConvertibleType序列元素
	public typealias Element = Wrapped
	/// 旧新值元组
	typealias ValueTuple = (oldValue: Wrapped, newValue: Wrapped)
	/// 核心Relay对象
	public let relay: BehaviorRelay<Wrapped>
	/// 赋值前通知
	private let willSetValueNotifier = PublishSubject<ValueTuple>()
	/// 赋值后通知
	private let didSetValueNotifier = PublishSubject<ValueTuple>()
	/// 设置为true,则订阅的conditionalValue事件序列不发送事件
	private var blockEvents = false
	
	/// 有条件的事件序列 | blockEvents为true时不发送事件
	/// 常用于控件之间的双向绑定
	public var conditionalValue: Observable<Wrapped> {
		relay.withUnretained(self).filter(\.0.passCondition).map(\.1)
	}
	
	/// 可发送事件的条件
	public var passCondition: Bool {
		blockEvents.isFalse
	}
	
	/// 更新值
	/// - Parameters:
	///   - newValue: 新值
	///   - sendEvent: 是否发送事件 | 外部需要订阅conditionalValue
	public func setValue(_ newValue: Wrapped, sendEvent: Bool) {
		/// 设置是否阻断事件发送
		blockEvents = !sendEvent
		/// 设置值, 外部如果订阅的话会收到通知
		wrappedValue = newValue
		/// 最后始终取消阻断事件
		blockEvents = false
	}
	
	public var projectedValue: Variable<Wrapped> {
		self
	}
	
	public init(wrappedValue: Wrapped) {
		relay = BehaviorRelay(value: wrappedValue)
	}
	
	public var wrappedValue: Wrapped {
		get { relay.value }
		set {
			let oldValue = relay.value
			let values = (oldValue, newValue)
			willSetValueNotifier.onNext(values)
			relay.accept(newValue)
			didSetValueNotifier.onNext(values)
		}
	}
	
	/// 跳过初始值后续的事件序列 | 常和.take(until: _someProperty.changed)配合使用
	/// 实现值变化后取消订阅的效果
	public var changed: Observable<Wrapped> {
		relay.skip(1)
	}
	
	/// 将要设置值时发送通知
	/// 注: 只有调用了wrappedValue的setter方法时,此序列才会触发.
	/// 直接引用relay对象进行双向绑定的情况此序列不调用
	var willSetValue: Observable<ValueTuple> {
		willSetValueNotifier.asObservable()
	}
	
	/// 设置完值时发送通知
	/// 注: 只有调用了wrappedValue的setter方法时,此序列才会触发.
	/// 直接引用relay对象进行双向绑定的情况此序列不调用
	var didSetValue: Observable<ValueTuple> {
		didSetValueNotifier.asObservable()
	}
	
	public func asObservable() -> RxSwift.Observable<Wrapped> {
		relay.asObservable()
	}
	
	public func subscribe<Observer>(_ observer: Observer) -> any Disposable where Observer : ObserverType, Wrapped == Observer.Element {
		asObservable().subscribe(observer)
	}
}
