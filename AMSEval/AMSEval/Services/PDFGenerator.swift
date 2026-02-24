import UIKit
import PDFKit

// MARK: - Layout Constants

private enum PDFLayout {
    static let pageSize = CGSize(width: 595, height: 842) // A4
    static let margin: CGFloat = 50
    static let sectionSpacing: CGFloat = 20
    static let lineSpacing: CGFloat = 6
    static let tableRowHeight: CGFloat = 24
    static let tablePadding: CGFloat = 8
}

private enum PDFColors {
    static let headerBlue = UIColor(red: 0.1, green: 0.21, blue: 0.36, alpha: 1.0) // #1a365d
    static let lightGray = UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0)
    static let tableBorder = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
}

private enum PDFFonts {
    static let title = UIFont.boldSystemFont(ofSize: 18)
    static let sectionHeader = UIFont.boldSystemFont(ofSize: 14)
    static let body = UIFont.systemFont(ofSize: 11)
    static let bodyBold = UIFont.boldSystemFont(ofSize: 11)
    static let table = UIFont.systemFont(ofSize: 10)
    static let tableBold = UIFont.boldSystemFont(ofSize: 10)
    static let caption = UIFont.systemFont(ofSize: 9)
}

/// Service for generating PDF reports of AMS evaluations
final class PDFGenerator {
    // MARK: - Properties

    private var currentY: CGFloat = 0
    private var pageNumber: Int = 0

    // MARK: - Public Methods

    /// Generate a PDF report for a person's evaluations
    /// - Parameters:
    ///   - person: The person whose evaluations to report
    ///   - evaluations: The evaluations to include
    ///   - dateRange: Optional date range filter
    /// - Returns: PDF data
    func generateReport(
        person: Person,
        evaluations: [Evaluation],
        dateRange: ClosedRange<Date>? = nil
    ) -> Data {
        let filteredEvaluations: [Evaluation]
        if let range = dateRange {
            filteredEvaluations = evaluations.filter { range.contains($0.timestamp) }
        } else {
            filteredEvaluations = evaluations
        }

        let sortedEvaluations = filteredEvaluations.sorted { $0.timestamp > $1.timestamp }

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextTitle as String: "AMS Evaluation Report - \(person.name)",
            kCGPDFContextAuthor as String: "AMS Evaluation App"
        ]

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(origin: .zero, size: PDFLayout.pageSize),
            format: format
        )

        let data = renderer.pdfData { context in
            self.pageNumber = 0
            self.beginNewPage(context: context)

            // Header
            drawHeader(person: person, evaluationCount: sortedEvaluations.count, context: context)

            // Summary Section
            if !sortedEvaluations.isEmpty {
                drawSummarySection(evaluations: sortedEvaluations, context: context)
            }

            // Evaluation Log
            drawEvaluationLog(evaluations: sortedEvaluations, context: context)

            // Footer on last page
            drawFooter(context: context)
        }

        return data
    }

    /// Generate filename for the PDF
    /// - Parameters:
    ///   - person: The person
    ///   - date: The generation date
    /// - Returns: Filename string
    static func generateFilename(for person: String, date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)
        let sanitizedName = person.replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "-")
        return "AMS_Report_\(sanitizedName)_\(dateString).pdf"
    }

    // MARK: - Private Drawing Methods

    private func beginNewPage(context: UIGraphicsPDFRendererContext) {
        context.beginPage()
        pageNumber += 1
        currentY = PDFLayout.margin
    }

    private func checkPageBreak(neededHeight: CGFloat, context: UIGraphicsPDFRendererContext) {
        let availableHeight = PDFLayout.pageSize.height - PDFLayout.margin - currentY
        if availableHeight < neededHeight {
            drawFooter(context: context)
            beginNewPage(context: context)
        }
    }

    private func drawHeader(person: Person, evaluationCount: Int, context: UIGraphicsPDFRendererContext) {
        // Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.title,
            .foregroundColor: PDFColors.headerBlue
        ]
        let title = "Acute Mountain Sickness Evaluation Report"
        title.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: titleAttributes)
        currentY += 28

        // Person name
        let nameAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.sectionHeader,
            .foregroundColor: UIColor.black
        ]
        person.name.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: nameAttributes)
        currentY += 20

        // Generation date and count
        let infoAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.body,
            .foregroundColor: UIColor.darkGray
        ]
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        let generatedDate = "Generated: \(formatter.string(from: Date()))"
        generatedDate.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: infoAttributes)

        let countText = "Total Evaluations: \(evaluationCount)"
        let countSize = countText.size(withAttributes: infoAttributes)
        countText.draw(
            at: CGPoint(x: PDFLayout.pageSize.width - PDFLayout.margin - countSize.width, y: currentY),
            withAttributes: infoAttributes
        )
        currentY += 16

        // Divider line
        let path = UIBezierPath()
        path.move(to: CGPoint(x: PDFLayout.margin, y: currentY))
        path.addLine(to: CGPoint(x: PDFLayout.pageSize.width - PDFLayout.margin, y: currentY))
        PDFColors.tableBorder.setStroke()
        path.lineWidth = 1
        path.stroke()
        currentY += PDFLayout.sectionSpacing
    }

    private func drawSummarySection(evaluations: [Evaluation], context: UIGraphicsPDFRendererContext) {
        checkPageBreak(neededHeight: 120, context: context)
        drawSectionHeader("Summary", context: context)

        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.body,
            .foregroundColor: UIColor.black
        ]
        let boldAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.bodyBold,
            .foregroundColor: UIColor.black
        ]

        // Monitoring period
        if let firstDate = evaluations.last?.timestamp,
           let lastDate = evaluations.first?.timestamp {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            let periodText = "Monitoring Period: \(formatter.string(from: firstDate)) - \(formatter.string(from: lastDate))"
            periodText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: bodyAttributes)
            currentY += 18
        }

        // Highest LLS score
        if let maxScore = evaluations.map({ $0.totalScore }).max() {
            let scoreText = "Highest Lake Louise Score: \(maxScore)"
            scoreText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: bodyAttributes)
            currentY += 18
        }

        // Lowest SpO2
        let spo2Values = evaluations.compactMap { $0.vitals.spo2 }
        if let minSpO2 = spo2Values.min() {
            let spo2Text = "Lowest SpO2 Recorded: \(minSpO2)%"
            spo2Text.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: bodyAttributes)
            currentY += 18
        }

        // Current status
        if let latest = evaluations.first {
            let statusText = "Current Status: \(latest.severity.rawValue.capitalized) (Score: \(latest.totalScore))"
            statusText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: boldAttributes)
            currentY += 18
        }

        currentY += PDFLayout.sectionSpacing
    }

    private func drawEvaluationLog(evaluations: [Evaluation], context: UIGraphicsPDFRendererContext) {
        drawSectionHeader("Evaluation Log", context: context)

        if evaluations.isEmpty {
            let noDataText = "No evaluations recorded."
            let attributes: [NSAttributedString.Key: Any] = [
                .font: PDFFonts.body,
                .foregroundColor: UIColor.darkGray
            ]
            noDataText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: attributes)
            currentY += 20
            return
        }

        for (index, evaluation) in evaluations.enumerated() {
            drawEvaluationEntry(evaluation, index: index + 1, context: context)
        }
    }

    private func drawEvaluationEntry(_ evaluation: Evaluation, index: Int, context: UIGraphicsPDFRendererContext) {
        checkPageBreak(neededHeight: 240, context: context)
        drawEntryHeader(evaluation: evaluation, index: index)
        drawLocationInfo(evaluation.location)
        drawScoreTable(evaluation.lakeLouiseScore, context: context)
        drawVitalsInfo(evaluation.vitals)
        drawNotesSection(evaluation.notes)
        drawEntrySeparator()
    }

    private func drawEntryHeader(evaluation: Evaluation, index: Int) {
        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.bodyBold,
            .foregroundColor: PDFColors.headerBlue
        ]
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        let headerText = "#\(index) - \(dateFormatter.string(from: evaluation.timestamp))"
        headerText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: headerAttributes)
        drawSeverityBadge(evaluation.severity)
        currentY += 24
    }

    private func drawSeverityBadge(_ severity: AMSSeverity) {
        let severityText = severity.rawValue.uppercased()
        let severityAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.tableBold,
            .foregroundColor: UIColor.white
        ]
        let severitySize = severityText.size(withAttributes: severityAttributes)
        let badgeRect = CGRect(
            x: PDFLayout.pageSize.width - PDFLayout.margin - severitySize.width - 16,
            y: currentY - 2,
            width: severitySize.width + 16,
            height: severitySize.height + 6
        )
        let badgePath = UIBezierPath(roundedRect: badgeRect, cornerRadius: 4)
        severityColor(for: severity).setFill()
        badgePath.fill()
        severityText.draw(
            at: CGPoint(x: badgeRect.minX + 8, y: badgeRect.minY + 3),
            withAttributes: severityAttributes
        )
    }

    private func drawLocationInfo(_ location: LocationData?) {
        guard let location = location, location.hasData else { return }
        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.bodyBold,
            .foregroundColor: UIColor.darkGray
        ]
        let valueAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.body,
            .foregroundColor: UIColor.black
        ]

        // Location name (if provided)
        if let name = location.locationName, !name.isEmpty {
            let nameText = "Location: \(name)"
            nameText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: labelAttributes)
            currentY += 16
        }

        // Altitude with source
        if let altitude = location.formattedAltitude {
            var altitudeText = "Altitude: \(altitude)"
            if let source = location.altitudeSource {
                altitudeText += " (\(source.rawValue))"
            }
            altitudeText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: valueAttributes)
            currentY += 16
        }

        // GPS coordinates
        if let coordinates = location.formattedCoordinates {
            let coordText = "Coordinates: \(coordinates)"
            coordText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: valueAttributes)
            currentY += 16
        }

        // Barometric pressure
        if let pressure = location.barometricPressure {
            let pressureText = String(format: "Barometric Pressure: %.1f hPa", pressure)
            pressureText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: valueAttributes)
            currentY += 16
        }
    }

    private func drawVitalsInfo(_ vitals: Vitals) {
        guard vitals.hasData else { return }
        let vitalsAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.body,
            .foregroundColor: UIColor.black
        ]
        var vitalsText = "Vitals: "
        if let spo2 = vitals.spo2 {
            vitalsText += "SpO2 \(spo2)%"
        }
        if let hr = vitals.heartRate {
            if vitals.spo2 != nil { vitalsText += ", " }
            vitalsText += "HR \(hr) bpm"
        }
        vitalsText.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: vitalsAttributes)
        currentY += 16
    }

    private func drawNotesSection(_ notes: String?) {
        guard let notes = notes, !notes.isEmpty else { return }
        let notesAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.body,
            .foregroundColor: UIColor.darkGray
        ]
        let notesText = "Notes: \(notes)"
        let contentWidth = PDFLayout.pageSize.width - (PDFLayout.margin * 2)
        let notesRect = CGRect(x: PDFLayout.margin, y: currentY, width: contentWidth, height: 40)
        notesText.draw(in: notesRect, withAttributes: notesAttributes)
        currentY += 24
    }

    private func drawEntrySeparator() {
        currentY += 8
        let separatorPath = UIBezierPath()
        separatorPath.move(to: CGPoint(x: PDFLayout.margin, y: currentY))
        separatorPath.addLine(to: CGPoint(x: PDFLayout.pageSize.width - PDFLayout.margin, y: currentY))
        PDFColors.lightGray.setStroke()
        separatorPath.lineWidth = 0.5
        separatorPath.stroke()
        currentY += PDFLayout.sectionSpacing
    }

    private func drawSectionHeader(_ title: String, context: UIGraphicsPDFRendererContext) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.sectionHeader,
            .foregroundColor: PDFColors.headerBlue
        ]
        title.draw(at: CGPoint(x: PDFLayout.margin, y: currentY), withAttributes: attributes)
        currentY += 24
    }

    private func severityColor(for severity: AMSSeverity) -> UIColor {
        switch severity {
        case .none: return UIColor.systemGreen
        case .mild: return UIColor.systemYellow
        case .moderate: return UIColor.systemOrange
        case .severe: return UIColor.systemRed
        }
    }
}

// MARK: - Table Drawing

extension PDFGenerator {
    fileprivate func drawScoreTable(_ score: LakeLouiseScore, context: UIGraphicsPDFRendererContext) {
        let tableX = PDFLayout.margin
        let tableWidth = PDFLayout.pageSize.width - (PDFLayout.margin * 2)
        let colWidths: [CGFloat] = [tableWidth * 0.5, tableWidth * 0.25, tableWidth * 0.25]

        drawTableHeader(tableX: tableX, tableWidth: tableWidth, colWidths: colWidths)
        drawTableRows(score: score, tableX: tableX, tableWidth: tableWidth, colWidths: colWidths)
        drawTableTotal(score: score, tableX: tableX, tableWidth: tableWidth, colWidths: colWidths)
    }

    private func drawTableHeader(tableX: CGFloat, tableWidth: CGFloat, colWidths: [CGFloat]) {
        let headerRect = CGRect(x: tableX, y: currentY, width: tableWidth, height: PDFLayout.tableRowHeight)
        PDFColors.headerBlue.setFill()
        UIBezierPath(rect: headerRect).fill()

        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.tableBold,
            .foregroundColor: UIColor.white
        ]

        "Symptom".draw(at: CGPoint(x: tableX + PDFLayout.tablePadding, y: currentY + 5), withAttributes: headerAttributes)
        "Score".draw(at: CGPoint(x: tableX + colWidths[0] + PDFLayout.tablePadding, y: currentY + 5), withAttributes: headerAttributes)
        "Description".draw(at: CGPoint(x: tableX + colWidths[0] + colWidths[1] + PDFLayout.tablePadding, y: currentY + 5), withAttributes: headerAttributes)
        currentY += PDFLayout.tableRowHeight
    }

    private func drawTableRows(score: LakeLouiseScore, tableX: CGFloat, tableWidth: CGFloat, colWidths: [CGFloat]) {
        let scores: [(String, Int, String?)] = [
            ("Headache", score.headache, LakeLouiseScore.headacheDescriptions[score.headache]),
            ("GI Symptoms", score.gastrointestinal, LakeLouiseScore.gastrointestinalDescriptions[score.gastrointestinal]),
            ("Fatigue", score.fatigue, LakeLouiseScore.fatigueDescriptions[score.fatigue]),
            ("Dizziness", score.dizziness, LakeLouiseScore.dizzinessDescriptions[score.dizziness])
        ]

        let rowAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.table,
            .foregroundColor: UIColor.black
        ]

        for (index, (symptom, value, description)) in scores.enumerated() {
            let rowRect = CGRect(x: tableX, y: currentY, width: tableWidth, height: PDFLayout.tableRowHeight)
            if index % 2 == 0 {
                PDFColors.lightGray.setFill()
                UIBezierPath(rect: rowRect).fill()
            }

            symptom.draw(at: CGPoint(x: tableX + PDFLayout.tablePadding, y: currentY + 5), withAttributes: rowAttributes)
            "\(value)".draw(at: CGPoint(x: tableX + colWidths[0] + PDFLayout.tablePadding, y: currentY + 5), withAttributes: rowAttributes)
            (description ?? "").draw(at: CGPoint(x: tableX + colWidths[0] + colWidths[1] + PDFLayout.tablePadding, y: currentY + 5), withAttributes: rowAttributes)
            currentY += PDFLayout.tableRowHeight
        }
    }

    private func drawTableTotal(score: LakeLouiseScore, tableX: CGFloat, tableWidth: CGFloat, colWidths: [CGFloat]) {
        let totalRect = CGRect(x: tableX, y: currentY, width: tableWidth, height: PDFLayout.tableRowHeight)
        PDFColors.headerBlue.withAlphaComponent(0.1).setFill()
        UIBezierPath(rect: totalRect).fill()

        let totalAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.tableBold,
            .foregroundColor: UIColor.black
        ]
        "Total".draw(at: CGPoint(x: tableX + PDFLayout.tablePadding, y: currentY + 5), withAttributes: totalAttributes)
        "\(score.totalScore)".draw(at: CGPoint(x: tableX + colWidths[0] + PDFLayout.tablePadding, y: currentY + 5), withAttributes: totalAttributes)
        currentY += PDFLayout.tableRowHeight + 8
    }
}

// MARK: - Footer Drawing

extension PDFGenerator {
    fileprivate func drawFooter(context: UIGraphicsPDFRendererContext) {
        let footerY = PDFLayout.pageSize.height - PDFLayout.margin + 10
        let contentWidth = PDFLayout.pageSize.width - (PDFLayout.margin * 2)

        drawFooterDivider(footerY: footerY)
        drawFooterContent(footerY: footerY, contentWidth: contentWidth)
    }

    private func drawFooterDivider(footerY: CGFloat) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: PDFLayout.margin, y: footerY - 10))
        path.addLine(to: CGPoint(x: PDFLayout.pageSize.width - PDFLayout.margin, y: footerY - 10))
        PDFColors.tableBorder.setStroke()
        path.lineWidth = 0.5
        path.stroke()
    }

    private func drawFooterContent(footerY: CGFloat, contentWidth: CGFloat) {
        let captionAttributes: [NSAttributedString.Key: Any] = [
            .font: PDFFonts.caption,
            .foregroundColor: UIColor.darkGray
        ]

        let disclaimer = "This report is for informational purposes only and does not constitute medical advice. Seek professional medical attention for AMS symptoms."
        let disclaimerRect = CGRect(x: PDFLayout.margin, y: footerY, width: contentWidth * 0.7, height: 30)
        disclaimer.draw(in: disclaimerRect, withAttributes: captionAttributes)

        let pageText = "Page \(pageNumber) | AMS Evaluation App"
        let pageSize = pageText.size(withAttributes: captionAttributes)
        pageText.draw(
            at: CGPoint(x: PDFLayout.pageSize.width - PDFLayout.margin - pageSize.width, y: footerY),
            withAttributes: captionAttributes
        )
    }
}
