//
//  DevelopRx.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/6.
//

import Foundation
import RxCocoa
import RxSwift

/// 声明周期跟随source的可释放资源,会持有source,持有一个释放方法,在source取消订阅的时候,会调用dispose方法
private struct ActivityToken<E>: ObservableConvertibleType, Disposable {
	private let _source: Observable<E>
	private let _dispose: Cancelable
	
	init(source: Observable<E>, disposeAction: @escaping () -> Void) {
		_source = source
		_dispose = Disposables.create(with: disposeAction)
	}
	
	func dispose() {
		_dispose.dispose()
	}
	
	func asObservable() -> Observable<E> {
		_source
	}
}

/**
 Enables monitoring of sequence computation.
 
 If there is at least one sequence computation in progress, `true` will be sent.
 When all activities complete `false` will be sent.
 */
public class ActivityIndicator : SharedSequenceConvertibleType {
	public typealias Element = Bool
	public typealias SharingStrategy = DriverSharingStrategy
	
	private let subscriptionDelay: RxTimeInterval
	private let recursiveLock = NSRecursiveLock()
	private let relay = BehaviorRelay(value: 0)
	private let isLoading: SharedSequence<SharingStrategy, Bool>
	
	public init(delayed subscriptionDelay: RxTimeInterval = .seconds(0), isProcessing: Bool = false) {
		self.subscriptionDelay = subscriptionDelay
		self.isLoading = relay
			.map(\.isPositive)
			.asObservable()
			.distinctUntilChanged()
			.asDriver(onErrorJustReturn: false)
		if isProcessing {
			increment(1)
		}
	}
	
	fileprivate func trackActivityOfObservable<Source: ObservableConvertibleType>(_ source: Source) -> Observable<Source.Element> {
		Observable.using {
			self.increment()
			return ActivityToken(source: source.asObservable(), disposeAction: self.decrement)
		} observableFactory: { token in
			token.asObservable()
		}
	}
	
	private func increment(_ value: Int = 1) {
		recursiveLock.lock()
		relay.accept(relay.value + value)
		recursiveLock.unlock()
	}
	
	private func decrement() {
		recursiveLock.lock()
		relay.accept(relay.value - 1)
		recursiveLock.unlock()
	}
	
	public func reset() {
		recursiveLock.lock()
		relay.accept(0)
		recursiveLock.unlock()
	}
	
	public func asSharedSequence() -> SharedSequence<SharingStrategy, Element> {
		isLoading.asObservable()
			.delaySubscription(subscriptionDelay, scheduler: MainScheduler.instance)
			.asDriver(onErrorJustReturn: false)
	}
}

extension ActivityIndicator {
	/// 只追踪前几个元素
	/// - Parameters:
	///   - elementCount: 追踪的元素个数
	///   - source: 信号源
	/// - Returns: Observable
	fileprivate func trackActivity<Source: ObservableConvertibleType>(first elementCount: Int, of source: Source) -> Observable<Source.Element> {
		let afterNext: (Source.Element) -> Void = { _ in
			self.decrement()
		}
		return Observable.using { () -> ActivityToken<Source.Element> in
			self.increment(elementCount)
			return ActivityToken(source: source.asObservable(), disposeAction: self.decrement)
		} observableFactory: { token in
			token.asObservable().do(afterNext: afterNext)
		}
	}
}

public extension ObservableConvertibleType {
	func trackActivity(first elementCount: Int, _ activityIndicator: ActivityIndicator) -> Observable<Element> {
		activityIndicator.trackActivity(first: elementCount, of: self)
	}
	
	func trackActivity(_ activityIndicator: ActivityIndicator) -> Observable<Element> {
		activityIndicator.trackActivityOfObservable(self)
	}
}

public extension Completable {
	func trackActivity(_ activityIndicator: ActivityIndicator) -> Completable {
		activityIndicator.trackActivityOfObservable(self).asCompletable()
	}
}
