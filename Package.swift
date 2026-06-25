// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DevelopKit",
	platforms: [.iOS(.v15)],
    products: [
		// 只做聚合不放具体实现, 可以放一些公共的类型定义, 其他模块都依赖它(引入UIKit和RxSwift)
        .library(name: "DevelopKit", targets: ["DevelopKit"]),
		// UIKit相关的工具库，其他模块都依赖它(引入UIKit但不引入RxSwift)
		.library(name: "DevelopUIKit", targets: ["DevelopUIKit"]),
		// RxSwift相关的工具库，其他模块都依赖它(引入RxSwift但不引入UIKit)
		.library(name: "DevelopRx", targets: ["DevelopRx"]),
		// 最基础的工具库，其他模块都依赖它(不引入UIKit和RxSwift)
		.library(name: "DevelopFoundation", targets: ["DevelopFoundation"]),
    ],
	dependencies: [
		.package(url: "https://github.com/devxoul/Then", branch: "main"),
		.package(url: "https://github.com/ReactiveX/RxSwift", exact: "6.9.1"),
		.package(url: "https://github.com/SnapKit/SnapKit", exact: "5.7.1"),
		.package(url: "https://github.com/nicklockwood/SwiftFormat", branch: "main"),
	],
    targets: [
        .target(name: "DevelopKit",
				dependencies: [
					"Then",
					"SnapKit",
					.target(name: "DevelopUIKit"),
					.target(name: "DevelopFoundation"),
					.target(name: "DevelopRx"),
				]
        ),
		.target(name: "DevelopRx",
				dependencies: [
					.target(name: "DevelopFoundation"),
					.product(name: "RxCocoa", package: "RxSwift"),
					.product(name: "RxSwift", package: "RxSwift"),
				]),
		.target(name: "DevelopUIKit",
				dependencies: [
					.target(name: "DevelopFoundation"),
				]),
		.target(name: "DevelopFoundation"),
		// MARK: - 下面都是测试Target
		.testTarget(name: "DevelopKitTests", dependencies: ["DevelopKit"]),
		.testTarget(name: "DevelopFoundationTests", dependencies: ["DevelopFoundation"]),
    ],
    swiftLanguageModes: [.v6]
)
