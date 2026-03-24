//
//  NavigationTests.swift
//  Navigation
//

import Testing
@testable import Navigation
import Core

@MainActor
struct NavigationTests {

    @Test("AppCoordinator navigates to stock detail")
    func testNavigateToDetail() {
        let coordinator = AppCoordinator()
        let stock = Stock.mock()

        coordinator.navigate(to: .stockDetail(stock))

        #expect(coordinator.path.count == 1)
    }

    @Test("AppCoordinator pops to root")
    func testPopToRoot() {
        let coordinator = AppCoordinator()
        let stock = Stock.mock()

        coordinator.navigate(to: .stockDetail(stock))
        coordinator.popToRoot()

        #expect(coordinator.path.isEmpty)
    }

    @Test("AppCoordinator presents sheet")
    func testPresentSheet() {
        let coordinator = AppCoordinator()

        coordinator.present(sheet: .search)

        #expect(coordinator.presentedSheet == .search)
    }

    @Test("AppCoordinator dismisses sheet")
    func testDismissSheet() {
        let coordinator = AppCoordinator()

        coordinator.present(sheet: .search)
        coordinator.dismiss()

        #expect(coordinator.presentedSheet == nil)
    }

    @Test("AppCoordinator pop does nothing when path is empty")
    func testPopEmpty() {
        let coordinator = AppCoordinator()

        coordinator.pop()

        #expect(coordinator.path.isEmpty)
    }

    @Test("AppRoute has correct title")
    func testRouteTitle() {
        let stock = Stock.mock(shortName: "Apple Inc.")

        let listRoute = AppRoute.stocksList
        let detailRoute = AppRoute.stockDetail(stock)

        #expect(listRoute.title == "Stocks")
        #expect(detailRoute.title == "Apple Inc.")
    }

    @Test("Sheet has correct id")
    func testSheetId() {
        let sheet = Sheet.search
        #expect(sheet.id == "search")
    }
}
