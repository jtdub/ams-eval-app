import SwiftUI
import PDFKit

/// View for previewing and exporting PDF reports
@MainActor
struct PDFExportView: View {
    let person: Person
    @Environment(\.dismiss) private var dismiss

    // Date range selection
    @State private var selectedRange: DateRangeOption = .all
    @State private var customStartDate = Date()
    @State private var customEndDate = Date()
    @State private var showingCustomDatePicker = false

    // PDF generation
    @State private var pdfData: Data?
    @State private var isGenerating = false

    // Share sheet
    @State private var showingShareSheet = false
    @State private var tempFileURL: URL?

    // Error handling
    @State private var exportError: Error?
    @State private var showingErrorAlert = false

    private let pdfGenerator = PDFGenerator()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Date range selector
                dateRangeSelector

                Divider()

                // PDF Preview
                if isGenerating {
                    loadingView
                } else if let data = pdfData {
                    PDFPreviewView(data: data)
                } else {
                    emptyStateView
                }

                Divider()

                // Share button
                shareButton
            }
            .navigationTitle("Export Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        cleanup()
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingCustomDatePicker) {
                customDatePickerSheet
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = tempFileURL {
                    ShareSheet(activityItems: [url])
                }
            }
            .alert("Export Failed", isPresented: $showingErrorAlert) {
                Button("Try Again") {
                    sharePDF()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                if let error = exportError {
                    Text("Could not save the PDF file: \(error.localizedDescription)")
                } else {
                    Text("An unknown error occurred while exporting the PDF.")
                }
            }
            .onAppear {
                generatePDF()
            }
            .onChange(of: selectedRange) { _, _ in
                if selectedRange != .custom {
                    generatePDF()
                }
            }
            .onDisappear {
                cleanup()
            }
        }
    }

    // MARK: - Date Range Selector

    private var dateRangeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Date Range")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(DateRangeOption.allCases) { option in
                    dateRangeButton(option)
                }
            }

            if selectedRange == .custom {
                HStack {
                    Text(formatDateRange())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Change") {
                        showingCustomDatePicker = true
                    }
                    .font(.caption)
                }
            }
        }
        .padding()
    }

    private func dateRangeButton(_ option: DateRangeOption) -> some View {
        Button {
            if option == .custom {
                showingCustomDatePicker = true
            } else {
                selectedRange = option
            }
        } label: {
            Text(option.label)
                .font(.subheadline)
                .fontWeight(selectedRange == option ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(selectedRange == option ? Color.accentColor : Color(.secondarySystemBackground))
                .foregroundStyle(selectedRange == option ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Views

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Generating PDF...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Evaluations", systemImage: "doc.text")
        } description: {
            Text("No evaluations found for the selected date range.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var shareButton: some View {
        Button {
            sharePDF()
        } label: {
            Label("Share PDF", systemImage: "square.and.arrow.up")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(pdfData == nil)
        .padding()
    }

    // MARK: - Custom Date Picker Sheet

    @ViewBuilder
    private var customDatePickerSheet: some View {
        NavigationStack {
            Form {
                DatePicker("Start Date", selection: $customStartDate, displayedComponents: .date)
                DatePicker("End Date", selection: $customEndDate, displayedComponents: .date)
            }
            .navigationTitle("Select Date Range")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingCustomDatePicker = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        selectedRange = .custom
                        showingCustomDatePicker = false
                        generatePDF()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - PDF Generation

    private func generatePDF() {
        isGenerating = true

        Task {
            do {
                let dateRange = calculateDateRange()
                let evaluations = person.sortedEvaluations

                let data = pdfGenerator.generateReport(
                    person: person,
                    evaluations: evaluations,
                    dateRange: dateRange
                )

                // Verify the PDF data is valid
                guard !data.isEmpty else {
                    throw PDFGenerationError.emptyData
                }

                await MainActor.run {
                    self.pdfData = data
                    self.isGenerating = false
                }
            } catch {
                await MainActor.run {
                    self.exportError = error
                    self.showingErrorAlert = true
                    self.isGenerating = false
                }
            }
        }
    }

    private func calculateDateRange() -> ClosedRange<Date>? {
        let calendar = Calendar.current
        let now = Date()

        switch selectedRange {
        case .all:
            return nil
        case .last7Days:
            let start = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return start...now
        case .last30Days:
            let start = calendar.date(byAdding: .day, value: -30, to: now) ?? now
            return start...now
        case .custom:
            return customStartDate...customEndDate
        }
    }

    private func formatDateRange() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "\(formatter.string(from: customStartDate)) - \(formatter.string(from: customEndDate))"
    }

    // MARK: - Share

    private func sharePDF() {
        guard let data = pdfData else { return }

        // Write to temp file
        let filename = PDFGenerator.generateFilename(for: person.name)
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)

        do {
            try data.write(to: tempURL)
            tempFileURL = tempURL
            showingShareSheet = true
        } catch {
            exportError = error
            showingErrorAlert = true
        }
    }

    private func cleanup() {
        // Clean up temp file
        if let url = tempFileURL {
            try? FileManager.default.removeItem(at: url)
        }
    }
}

// MARK: - PDF Generation Error

enum PDFGenerationError: LocalizedError {
    case emptyData
    case generationFailed

    var errorDescription: String? {
        switch self {
        case .emptyData:
            return "PDF generation produced no data"
        case .generationFailed:
            return "Failed to generate PDF report"
        }
    }
}

// MARK: - Date Range Option

enum DateRangeOption: String, CaseIterable, Identifiable {
    case all
    case last7Days
    case last30Days
    case custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "All"
        case .last7Days: return "7 Days"
        case .last30Days: return "30 Days"
        case .custom: return "Custom"
        }
    }
}

// MARK: - PDF Preview View

struct PDFPreviewView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if let document = PDFDocument(data: data) {
            uiView.document = document
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    let person = Person(name: "John Smith")
    return PDFExportView(person: person)
}
