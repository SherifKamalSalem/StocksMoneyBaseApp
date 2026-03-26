//
//  StocksMoneyBaseAppTests.swift
//  StocksMoneyBaseApp
//
//  App-level test entry point.
//  All feature and unit tests live in their respective SPM package test targets
//  (CoreTests, NetworkingTests, StocksListFeatureTests, StockDetailFeatureTests, NavigationTests).
//  This file exists so the StocksMoneyBaseAppTests bundle has a valid executable to load.
//

import Testing

struct StocksMoneyBaseAppTests {

    @Test("App target test bundle loads successfully")
    func testBundleLoads() {
        #expect(true)
    }
}
