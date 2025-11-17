//
//  ContentView.swift
//  FabCalendar
//
//  Created by Fabrizio Langella on 07/11/25.
//
//  Compatibilità: iOS 18.0+
//

import SwiftUI

struct ContentView: View {
    @State private var displayedMonth = Date()
    private let calendar = Calendar.current
    private let daySpacing: CGFloat = 12
    private let horizontalContentPadding: CGFloat = 20
    
    private static let monthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "LLLL yyyy"
        return f
    }()
    
    private var weekdays: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let idx = calendar.firstWeekday - 1
        return Array(symbols[idx...]) + Array(symbols[..<idx])
    }
    
    private var days: [CalendarDay] { generateDays(for: displayedMonth) }
    
    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let layout = layoutInfo(for: proxy.size)
                ZStack {
                    backgroundGradient.ignoresSafeArea()
                    VStack(spacing: 20) {
                        header.padding(.top, 150)
                        weekdayHeader
                        dayGrid(layout: layout)
                        Spacer()
                        monthTabBar
                    }
                    .padding(.horizontal, horizontalContentPadding)
                    .padding(.bottom, 24)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) { customNavigationTitle }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var customNavigationTitle: some View {
        HStack(spacing: 8) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(LinearGradient(colors: [.init(red: 0.95, green: 0.3, blue: 0.3), .init(red: 0.8, green: 0.15, blue: 0.15)], startPoint: .leading, endPoint: .trailing))
            Text("FabCalendar")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.white, .init(red: 0.95, green: 0.7, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .white.opacity(0.2), radius: 10, x: 0, y: 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(LinearGradient(colors: [.init(red: 0.9, green: 0.3, blue: 0.3).opacity(0.6), .init(red: 0.6, green: 0.15, blue: 0.15).opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                )
        )
    }
    
    private var header: some View {
        Text(Self.monthFormatter.string(from: displayedMonth))
            .font(.system(.largeTitle, design: .rounded, weight: .bold))
            .foregroundStyle(.white)
            .animation(.none, value: displayedMonth)
    }
    
    private var monthTabBar: some View {
        HStack(spacing: 12) {
            monthTabButton(title: "Precedente", icon: "chevron.left") { changeMonth(by: -1) }
            monthTabButton(title: "Oggi", icon: "calendar") { displayedMonth = Date() }
            monthTabButton(title: "Successivo", icon: "chevron.right") { changeMonth(by: 1) }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(red: 0.15, green: 0.05, blue: 0.05).opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(LinearGradient(colors: [.init(red: 0.6, green: 0.15, blue: 0.15).opacity(0.5), .init(red: 0.3, green: 0.1, blue: 0.1).opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        )
    }
    
    private func monthTabButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 14, weight: .semibold))
                Text(title).font(.system(size: 14, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(red: 0.3, green: 0.1, blue: 0.1).opacity(0.4)))
        }
    }
    
    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(weekdays, id: \.self) {
                Text($0)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color(red: 0.9, green: 0.7, blue: 0.7))
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(red: 0.2, green: 0.05, blue: 0.05).opacity(0.4)))
    }
    
    private func dayGrid(layout: CalendarLayout) -> some View {
        LazyVGrid(columns: layout.columns, spacing: daySpacing) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                dayCell(for: day, layout: layout)
            }
        }
        .frame(maxWidth: .infinity, minHeight: layout.gridHeight, idealHeight: layout.gridHeight, maxHeight: layout.gridHeight, alignment: .top)
    }
    
    private func dayCell(for day: CalendarDay, layout: CalendarLayout) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(dayBackground(for: day))
                .shadow(color: .black.opacity(day.isToday ? 0.4 : 0.15), radius: day.isToday ? 8 : 4, x: 0, y: 3)
            Text(day.label)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(textColor(for: day))
        }
        .frame(width: layout.cellSize, height: layout.cellSize)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(day.isToday ? Color(red: 0.95, green: 0.3, blue: 0.3).opacity(0.8) : .white.opacity(0.15), lineWidth: day.date == nil ? 0 : 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.accessibilityLabel ?? "Empty cell")
        .accessibilityHidden(day.date == nil)
    }
    
    private func changeMonth(by value: Int) {
        if let newDate = calendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newDate
        }
    }
    
    private func generateDays(for date: Date) -> [CalendarDay] {
        guard let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: date)),
              let dayRange = calendar.range(of: .day, in: .month, for: date) else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let leadingEmpty = (firstWeekday - calendar.firstWeekday + 7) % 7
        var days: [CalendarDay] = []
        
        days += (0..<leadingEmpty).map { _ in CalendarDay(date: nil, label: "", isToday: false) }
        
        for day in dayRange {
            if let currentDay = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(CalendarDay(date: currentDay, label: "\(day)", isToday: calendar.isDate(currentDay, inSameDayAs: Date())))
            }
        }
        
        let trailingEmpty = (7 - (days.count % 7)) % 7
        if trailingEmpty > 0 {
            days += (0..<trailingEmpty).map { _ in CalendarDay(date: nil, label: "", isToday: false) }
        }
        
        return days
    }
    
    private func layoutInfo(for size: CGSize) -> CalendarLayout {
        let columnsCount = 7
        let totalWidth = max(size.width - horizontalContentPadding * 2, 0)
        let availableWidth = totalWidth - daySpacing * CGFloat(columnsCount - 1)
        let cellSize = max(availableWidth / CGFloat(columnsCount), 0)
        let totalRows = max(days.count / columnsCount, 1)
        let gridHeight = cellSize * CGFloat(totalRows) + daySpacing * CGFloat(max(totalRows - 1, 0))
        return CalendarLayout(
            columns: Array(repeating: GridItem(.flexible(), spacing: daySpacing), count: columnsCount),
            cellSize: cellSize,
            gridHeight: gridHeight
        )
    }
    
    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [.black, .init(red: 0.15, green: 0.05, blue: 0.05), .init(red: 0.35, green: 0.08, blue: 0.08), .init(red: 0.55, green: 0.12, blue: 0.12)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private func dayBackground(for day: CalendarDay) -> Color {
        guard let date = day.date else { return .white.opacity(0.05) }
        if calendar.isDateInToday(date) { return Color(red: 0.9, green: 0.2, blue: 0.2).opacity(0.4) }
        if calendar.isDateInWeekend(date) { return Color(red: 0.4, green: 0.1, blue: 0.1).opacity(0.3) }
        return .white.opacity(0.1)
    }
    
    private func textColor(for day: CalendarDay) -> Color {
        guard let date = day.date else { return .clear }
        if calendar.isDateInToday(date) { return .white }
        if calendar.isDateInWeekend(date) { return Color(red: 0.95, green: 0.5, blue: 0.5) }
        return .white.opacity(0.95)
    }
    
    private struct CalendarDay {
        let date: Date?
        let label: String
        let isToday: Bool
        var accessibilityLabel: String? {
            guard let date else { return nil }
            let f = DateFormatter()
            f.dateStyle = .full
            return f.string(from: date)
        }
    }
    
    private struct CalendarLayout {
        let columns: [GridItem]
        let cellSize: CGFloat
        let gridHeight: CGFloat
    }
}

#Preview {
    ContentView()
}
