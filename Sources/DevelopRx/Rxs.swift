//
//  Rxs.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation
import DevelopFoundation
import RxSwift

// MARK: - Observable of Collection
public extension ObservableConvertibleType where Element: Collection {
	
	func removeDuplicates<Value>(at keyPath: KeyPath<Element.Element, Value>) -> Observable<[Element.Element]> where Value: Equatable {
		asObservable().map { collection in
			collection.removeDuplicates(at: keyPath)
		}
	}
	
	var isEmpty: Observable<Bool> {
		asObservable().map(\.isEmpty)
	}
	
	var isNotEmpty: Observable<Bool> {
		asObservable().map(\.isNotEmpty)
	}
	
	/// Emit filled elements only.
	var filled: Observable<Element> {
		asObservable().compactMap(\.filledOrNil)
	}
	
	/// Emit nil if the collection is empty.
	var filledOrNil: Observable<Element?> {
		asObservable().map(\.filledOrNil)
	}
}

public extension ObservableConvertibleType {
	/// 经过一段时间丢弃序列
	/// - Parameter dueTime: 超时时间 | 延迟执行时间
	/// - Parameter scheduler: 计时器运行Scheduler
	/// - Returns: 新事件序列
	func dispose(after dueTime: RxTimeInterval, scheduler: any SchedulerType = MainScheduler.instance) -> Observable<Element> {
		/// 超时定时器
		let timeout = Observable<Int>.timer(dueTime, period: .seconds(1), scheduler: scheduler).take(1)
		/// 返回新的事件序列
		return asObservable().take(until: timeout)
	}
	
	/// 发生错误时使用应急方案
	/// - Parameter fallback: 应急方案序列
	/// - Returns: 事件序列
	func `catch`<T>(fallback: T) -> Observable<Element> where T: ObservableConvertibleType, T.Element == Element {
		asObservable().catch { _ in
			fallback.asObservable()
		}
	}
	
	// MARK: - 将固定的元素发送给指定的Observers
	public func assign<T, Observer: ObserverType>(_ designated: @escaping @autoclosure () -> T, to observers: Observer...) -> Observable<Element> where Observer.Element == T {
		assign(designated(), to: observers)
	}
	
	public func assign<T, Observer: ObserverType>(_ designated: @escaping @autoclosure () -> T, to observers: Observer...) -> Observable<Element> where Observer.Element == T? {
		assign(designated(), to: observers)
	}
	
	public func assign<T, Observers: Sequence>(_ designated: @escaping @autoclosure () -> T, to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == T {
		let designated = designated()
		let onNext: (Element) throws -> Void = { _ in
			observers.forEach { observer in
				observer.onNext(designated)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	public func assign<T, Observers: Sequence>(_ designated: @escaping @autoclosure () -> T, to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == T? {
		let designated = designated()
		let onNext: (Element) throws -> Void = { _ in
			observers.forEach { observer in
				observer.onNext(designated)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	// MARK: - 将转换后的元素发送给指定的Observers | 返回原序列
	public func assign<Transformed, Observer: ObserverType>(_ transform: @escaping (Element) throws -> Transformed, to observers: Observer...) -> Observable<Element> where Observer.Element == Transformed {
		assign(transform, to: observers)
	}
	
	public func assign<Transformed, Observer: ObserverType>(_ transform: @escaping (Element) throws -> Transformed, to observers: Observer...) -> Observable<Element> where Observer.Element == Transformed? {
		assign(transform, to: observers)
	}
	
	public func assign<Transformed, Observers: Sequence>(_ transform: @escaping (Element) throws -> Transformed, to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == Transformed {
		let onNext: (Element) throws -> Void = { element in
			let transformed = try transform(element)
			observers.forEach { observer in
				observer.onNext(transformed)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	public func assign<Transformed, Observers: Sequence>(_ transform: @escaping (Element) throws -> Transformed, to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == Transformed? {
		let onNext: (Element) throws -> Void = { element in
			let transformed = try transform(element)
			observers.forEach { observer in
				observer.onNext(transformed)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	// MARK: - 将元素发送给指定的Observers
	/// 利用旁路特性为观察者赋值
	/// - Parameter observers: 观察者类型
	/// - Returns: Observable<Element>
	public func assign<Observer>(to observers: Observer...) -> Observable<Element> where Observer: ObserverType, Observer.Element == Element {
		assign(to: observers)
	}
	
	/// 利用旁路特性为观察者赋值
	/// - Parameter observers: 观察者类型
	/// - Returns: Observable<Element?>
	public func assign<Observer>(to observers: Observer...) -> Observable<Element> where Observer: ObserverType, Observer.Element == Element? {
		assign(to: observers)
	}
	
	/// 利用旁路特性为观察者赋值
	/// - Parameter observers: 观察者类型
	/// - Returns: Observable<Element>
	public func assign<Observers: Sequence>(to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == Element {
		let onNext: (Element) -> Void = { element in
			observers.forEach { observer in
				observer.onNext(element)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	/// 利用旁路特性为观察者赋值
	/// - Parameter observers: 观察者类型
	/// - Returns: Observable<Element?>
	public func assign<Observers: Sequence>(to observers: Observers) -> Observable<Element> where Observers.Element: ObserverType, Observers.Element.Element == Element? {
		let onNext: (Element) -> Void = { element in
			observers.forEach { observer in
				observer.onNext(element)
			}
		}
		return asObservable().do(onNext: onNext)
	}
	
	/// 序列结束时回调Closure
	/// - Parameters:
	///   - blockByError: 发生Error时是否继续执行下一步
	///   - nextStep: 下一步执行的Closure
	@discardableResult
	public func then(blockByError: Bool = false, _ nextStep: @escaping (Error?) -> Void) -> Disposable {
		asObservable()
			.ignoreElements()
			.asCompletable()
			.subscribe { event in
				switch event {
				case .completed:
					nextStep(nil)
				case .error(let error):
					if !blockByError {
						nextStep(error)
					}
				}
			}
	}
}
