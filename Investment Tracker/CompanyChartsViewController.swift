//
//  CompanyChartsViewController.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import Foundation
import UIKit
import SwiftUI
import Charts
import CoreData

class CompanyChartsViewController: UIViewController {
    
    var company: Company!
    private let context = CoreDataManager.context
    
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    
    private var allTransactions: [Transaction] = []
    
    // MARK: - Data Models
    
    struct MonthBucket: Identifiable {
        let id = UUID()
        let monthLabel: String
        let monthDate: Date
        let invested: Double
        let returned: Double
    }
    
    struct MemberShare: Identifiable {
        let id = UUID()
        let name: String
        let invested: Double
    }
    
    struct BalancePoint: Identifiable {
        let id = UUID()
        let date: Date
        let balance: Double
    }
    
    // Colors (SwiftUI)
    private let investColor = Color.blue
    private let returnColor = Color.green
    private let netColor = Color.orange
    private let piePalette: [Color] = [
        .blue, .green, .orange, .purple, .pink, .teal, .indigo, .red
    ]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Charts"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        
        setupScroll()
        loadData()
        buildCharts()
    }
    
    private func setupScroll() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32)
        ])
    }
    
    private func loadData() {
        allTransactions = (company.transactions as? Set<Transaction> ?? [])
            .sorted { ($0.date ?? .distantPast) < ($1.date ?? .distantPast) }
    }
    
    private func buildCharts() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        contentStack.addArrangedSubview(makeBarCard())
        contentStack.addArrangedSubview(makePieCard())
        contentStack.addArrangedSubview(makeLineCard())
    }
    
    // MARK: - Monthly Bar Chart
    
    private func monthlyBuckets() -> [MonthBucket] {
        let cal = Calendar.current
        let labelDF = DateFormatter()
        labelDF.dateFormat = "MMM yy"
        let keyDF = DateFormatter()
        keyDF.dateFormat = "yyyy-MM"
        
        var map: [String: (date: Date, inv: Double, ret: Double)] = [:]
        
        for tx in allTransactions where tx.type != "settlement" {
            let date = tx.date ?? Date()
            let key = keyDF.string(from: date)
            let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: date)) ?? date
            var entry = map[key] ?? (monthStart, 0, 0)
            if tx.type == "invest" {
                entry.inv += tx.amount
            } else {
                entry.ret += tx.amount
            }
            map[key] = entry
        }
        
        return map.values
            .sorted { $0.date < $1.date }
            .map { MonthBucket(monthLabel: labelDF.string(from: $0.date),
                               monthDate: $0.date,
                               invested: $0.inv,
                               returned: $0.ret) }
    }
    
    private func makeBarCard() -> UIView {
        let card = makeCard(title: "Invested vs Returned (Monthly)")
        let buckets = monthlyBuckets()
        
        guard !buckets.isEmpty else {
            card.addArrangedSubview(makeEmptyLabel("No monthly data yet."))
            return wrapCard(card)
        }
        
        let chart = Chart {
            ForEach(buckets) { bucket in
                BarMark(
                    x: .value("Month", bucket.monthLabel),
                    y: .value("Amount", bucket.invested)
                )
                .foregroundStyle(by: .value("Type", "Invested"))
                .position(by: .value("Type", "Invested"))
                
                BarMark(
                    x: .value("Month", bucket.monthLabel),
                    y: .value("Amount", bucket.returned)
                )
                .foregroundStyle(by: .value("Type", "Returned"))
                .position(by: .value("Type", "Returned"))
            }
        }
            .chartForegroundStyleScale([
                "Invested": investColor,
                "Returned": returnColor
            ])
            .chartLegend(position: .bottom, spacing: 8)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(self.compactNumber(v))
                        }
                    }
                }
            }
        
        embed(chart, height: 230, in: card)
        return wrapCard(card)
    }
    
    // MARK: - Pie Chart
    
    private func memberShares() -> [MemberShare] {
        var totals: [String: Double] = [:]
        for tx in allTransactions where tx.type == "invest" {
            let name = tx.member?.name ?? "Unknown"
            totals[name, default: 0] += tx.amount
        }
        return totals
            .filter { $0.value > 0 }
            .map { MemberShare(name: $0.key, invested: $0.value) }
            .sorted { $0.invested > $1.invested }
    }
    
    private func makePieCard() -> UIView {
        let card = makeCard(title: "Investment Share by Member")
        let shares = memberShares()
        
        guard !shares.isEmpty else {
            card.addArrangedSubview(makeEmptyLabel("No investments to show."))
            return wrapCard(card)
        }
        
        let total = shares.reduce(0) { $0 + $1.invested }
        
        // Donut chart with center overlay
        let chart = ZStack {
            Chart {
                ForEach(Array(shares.enumerated()), id: \.element.id) { index, share in
                    SectorMark(
                        angle: .value("Invested", share.invested),
                        innerRadius: .ratio(0.6),
                        angularInset: 1.5
                    )
                    .cornerRadius(4)
                    .foregroundStyle(self.piePalette[index % self.piePalette.count])
                }
            }
            
            VStack(spacing: 2) {
                Text("Total Invested")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(CurrencyFormatter.format(total, showDecimals: false))
                    .font(.system(size: 15, weight: .bold))
            }
        }
        
        embed(chart, height: 230, in: card)
        
        // Legend
        let legendStack = UIStackView()
        legendStack.axis = .vertical
        legendStack.spacing = 6
        
        for (i, share) in shares.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.alignment = .center
            
            let dot = UIView()
            dot.backgroundColor = UIColor(piePalette[i % piePalette.count])
            dot.layer.cornerRadius = 5
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.widthAnchor.constraint(equalToConstant: 10).isActive = true
            dot.heightAnchor.constraint(equalToConstant: 10).isActive = true
            
            let pct = total > 0 ? (share.invested / total) * 100 : 0
            let label = UILabel()
            label.text = "\(share.name) — \(CurrencyFormatter.format(share.invested, showDecimals: false)) (\(String(format: "%.1f", pct))%)"
            label.font = .preferredFont(forTextStyle: .footnote)
            label.textColor = .label
            
            row.addArrangedSubview(dot)
            row.addArrangedSubview(label)
            legendStack.addArrangedSubview(row)
        }
        
        card.addArrangedSubview(legendStack)
        return wrapCard(card)
    }
    
    // MARK: - Line Chart
    
    private func balancePoints() -> [BalancePoint] {
        guard !allTransactions.isEmpty else { return [] }
        
        var daily: [Date: Double] = [:]
        let cal = Calendar.current
        for tx in allTransactions where tx.type != "settlement" {
            let day = cal.startOfDay(for: tx.date ?? Date())
            let delta = tx.type == "invest" ? tx.amount : -tx.amount
            daily[day, default: 0] += delta
        }
        
        var running: Double = 0
        var points: [BalancePoint] = []
        for day in daily.keys.sorted() {
            running += daily[day] ?? 0
            points.append(BalancePoint(date: day, balance: running))
        }
        return points
    }
    
    private func makeLineCard() -> UIView {
        let card = makeCard(title: "Running Net Balance")
        let points = balancePoints()
        
        guard !points.isEmpty else {
            card.addArrangedSubview(makeEmptyLabel("Not enough data yet."))
            return wrapCard(card)
        }
        
        let chart = Chart {
            ForEach(points) { point in
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Balance", point.balance)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [self.netColor.opacity(0.35), self.netColor.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
                
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Balance", point.balance)
                )
                .foregroundStyle(self.netColor)
                .interpolationMethod(.catmullRom)
                
                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Balance", point.balance)
                )
                .foregroundStyle(self.netColor)
            }
        }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(self.shortDate(date))
                        }
                    }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(self.compactNumber(v))
                        }
                    }
                }
            }
        
        embed(chart, height: 230, in: card)
        return wrapCard(card)
    }
    
    // MARK: - Embedding & Helpers
    
    private func embed<V: View>(_ view: V, height: CGFloat, in stack: UIStackView) {
        let host = UIHostingController(rootView: view)
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(host)
        stack.addArrangedSubview(host.view)
        host.view.heightAnchor.constraint(equalToConstant: height).isActive = true
        host.didMove(toParent: self)
    }
    
    private func compactNumber(_ value: Double) -> String {
        let absV = abs(value)
        if absV >= 1_000_000 { return String(format: "%.1fM", value / 1_000_000) }
        if absV >= 1000 { return String(format: "%.0fk", value / 1000) }
        return String(format: "%.0f", value)
    }
    
    private func shortDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "d MMM"
        return df.string(from: date)
    }
    
    private func makeCard(title: String) -> UIStackView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label
        
        let card = UIStackView(arrangedSubviews: [titleLabel])
        card.axis = .vertical
        card.spacing = 8
        return card
    }
    
    private func wrapCard(_ stack: UIStackView) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemGroupedBackground
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14)
        ])
        return container
    }
    
    private func makeEmptyLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.numberOfLines = 0
        return l
    }
}
