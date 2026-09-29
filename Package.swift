// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DevelopKit",
	platforms: [.iOS(.v15)],
    products: [
		// 只做聚合不放具体实现可以放一些公共的类型定义
        .library(name: "DevelopKit", targets: ["DevelopKit"]),
		// RxSwift相关的工具库，其他模块都依赖它(引入RxSwift/UIKit)
		.library(name: "DevelopRx", targets: ["DevelopRx"]),
		// UIKit相关的工具库，其他模块都依赖它(引入UIKit但不引入RxSwift)
		.library(name: "DevelopUIKit", targets: ["DevelopUIKit"]),
		// 最基础的工具库，其他模块都依赖它(不引入UIKit和RxSwift)
		.library(name: "DevelopFoundation", targets: ["DevelopFoundation"]),
    ],
	dependencies: [
		.package(url: "https://github.com/devxoul/Then", branch: "main"),
		.package(url: "https://github.com/ReactiveX/RxSwift", exact: "6.10.2"),
		// .package(url: "https://github.com/RxSwiftCommunity/NSObject-Rx", branch: "master"),
		.package(url: "https://github.com/SnapKit/SnapKit", branch: "develop"),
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
					// .product(name: "NSObject-Rx", package: "NSObject-Rx"),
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
