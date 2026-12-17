//
//  YearPicker.swift
//  MossClientUI
//

import UIKit

open class YearPicker: UIPickerView, UIPickerViewDelegate, UIPickerViewDataSource {

    /// Minimum year (default 2025)
    public var minYear: Int = 2025

    /// Maximum year (default 2050)
    public var maxYear: Int = 2050

    /// Currently selected year
    public private(set) var selectedYear: Int

    /// Year change callback
    public var onYearChanged: ((Int) -> Void)?

    // MARK: - Internal Data

    private lazy var years: [Int] = {
        Array(minYear...maxYear)
    }()

    // MARK: - Init

    /// - Parameters:
    ///   - defaultYear: The year selected by default
    ///   - maxYear: The maximum selectable year
    public init(
        defaultYear: Int = Calendar.current.component(.year, from: Date()),
        maxYear: Int = 2050
    ) {
        self.maxYear = maxYear
        // Correct the initial year
        let validDefault = min(max(defaultYear, minYear), maxYear)
        self.selectedYear = validDefault

        super.init(frame: .zero)

        self.delegate = self
        self.dataSource = self

        // Scroll to the current year
        if let index = years.firstIndex(of: validDefault) {
            self.selectRow(index, inComponent: 0, animated: false)
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Picker View Delegate & DataSource

    open func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    open func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        years.count
    }

    open func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        "\(years[row])"
    }

    open func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let year = years[row]

        selectedYear = year
        onYearChanged?(year)
    }

    // MARK: - Public Method

    /// Externally callable: sets the year and scrolls automatically
    open func setYear(_ year: Int, animated: Bool = true) {
        let currentYear = Calendar.current.component(.year, from: Date())
        let effectiveMax = min(maxYear, currentYear)
        let valid = min(max(year, minYear), effectiveMax)
        selectedYear = valid

        if let index = years.firstIndex(of: valid) {
            self.selectRow(index, inComponent: 0, animated: animated)
        }
    }
}
