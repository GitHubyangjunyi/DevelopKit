//
//  ObservableTypeExtensions.swift
//  DevelopKit
//
//  Created by 杨俊艺 on 2026/6/25.
//

import Foundation
import RxSwift
import DevelopFoundation

// MARK: -- 过滤
public extension ObservableType where Element: Sequence {
	/// 过滤序列中的元素
	public func filter(_ predicate: @escaping (Element.Element) -> Bool) -> Observable<[Element.Element]> {
		return self.map { $0.filter(predicate) }
	}
	
	/// 映射序列中的元素
	public func map<T>(_ transform: @escaping (Element.Element) -> T) -> Observable<[T]> {
		return self.map { $0.map(transform) }
	}
	
	/// 紧凑映射序列中的元素
	public func compactMap<T>(_ transform: @escaping (Element.Element) -> T?) -> Observable<[T]> {
		return self.map { $0.compactMap(transform) }
	}
	
	/// 过滤，静态bool值是否过滤
	public func filter(if condition: Bool, _ predicate: @escaping (Element.Element) -> Bool) -> Observable<[Element.Element]> {
		return self.map { items in
			condition ? items.filter(predicate) : Array(items)
		}
	}
	
	/// 过滤，动态Observable<bool>来是否过滤数据
	public func filter(when condition: Observable<Bool>, _ predicate: @escaping (Element.Element) -> Bool) -> Observable<[Element.Element]> {
		return self.withLatestFrom(condition) { items, shouldFilter in
			shouldFilter ? items.filter(predicate) : Array(items)
		}
	}
}


// MARK: -- 排序
public extension ObservableType where Element: Sequence {
	/// 对序列进行排序映射
	func mapSorted(by areInIncreasingOrder: @escaping (Element.Element, Element.Element) -> Bool) -> Observable<[Element.Element]> {
		return self.map { sequence in
			return sequence.sorted(by: areInIncreasingOrder)
		}
	}
	
	/// 对可比较的元素进行排序
	func mapSorted<Value: Comparable>(by keyPath: KeyPath<Element.Element, Value>, ascending: Bool = false) -> Observable<[Element.Element]> {
		return self.map { sequence in
			if ascending {
				return sequence.sorted { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
			} else {
				return sequence.sorted { $0[keyPath: keyPath] > $1[keyPath: keyPath] }
			}
		}
	}
}

// MARK: -- 过滤
public extension ObservableType where Element: OptionalType {
	/// 过滤掉 nil 值
	func filterNil() -> Observable<Element.Wrapped> {
		return self.flatMap { element -> Observable<Element.Wrapped> in
			element.optionalValue.map { .just($0) }.or(.empty())
		}
	}
}
