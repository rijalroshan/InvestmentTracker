//
//  CompanyExporter.swift
//  Investment Tracker
//
//  Created by Roshan Rijal on 24/12/2026.
//

import UIKit

enum CompanyExporter {
    
    // MARK: - CSV
    
    static func generateCSV(company: Company,
                            transactions: [Transaction],
                            on viewController: UIViewController) -> URL? {
        var rows: [String] = []
        rows.append("Date,Type,Member,Amount,Description")
        
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        
        for tx in transactions {
            let date = df.string(from: tx.date ?? Date())
            let type = tx.type == "invest" ? "Invest" : "Return"
            let member = csvEscape(tx.member?.name ?? "Unknown")
            let amount = String(format: "%.2f", tx.amount)
            let desc = csvEscape(tx.itemDescription ?? "")
            rows.append("\(date),\(type),\(member),\(amount),\(desc)")
        }
        
        let csv = rows.joined(separator: "\n")
        let safeName = (company.name ?? "Company")
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(safeName)_Transactions.csv")
        
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            let alert = UIAlertController(title: "Export Failed",
                                          message: error.localizedDescription,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            viewController.present(alert, animated: true)
            return nil
        }
    }
    
    private static func csvEscape(_ text: String) -> String {
        if text.contains(",") || text.contains("\"") || text.contains("\n") {
            return "\"\(text.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return text
    }
    
    // MARK: - PDF
    
    static func generatePDF(company: Company,
                            members: [(name: String, invested: Double, returned: Double)],
                            settlements: [(from: String, to: String, amount: Double)],
                            totalInvested: Double,
                            totalReturned: Double,
                            transactions: [Transaction]) -> URL? {
        
        let pageWidth: CGFloat = 595
        let pageHeight: CGFloat = 842
        let margin: CGFloat = 40
        
        // Force light-mode static colors so PDF always renders dark text on white
        let lightTraits = UITraitCollection(userInterfaceStyle: .light)
        let primaryText = UIColor.black
        let secondaryText = UIColor(white: 0.35, alpha: 1.0)
        let accentBlue = UIColor(red: 0.0, green: 0.35, blue: 0.85, alpha: 1.0)
        let accentGreen = UIColor(red: 0.10, green: 0.55, blue: 0.25, alpha: 1.0)
        let separatorColor = UIColor(white: 0.80, alpha: 1.0)
        
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
        
        let data = renderer.pdfData { ctx in
            var y: CGFloat = margin
            
            func newPage() {
                ctx.beginPage()
                
                // White page background — critical for opaque PDFs
                UIColor.white.setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
                
                y = margin
            }
            
            func ensureSpace(_ needed: CGFloat) {
                if y + needed > pageHeight - margin {
                    newPage()
                }
            }
            
            func drawText(_ text: String,
                          font: UIFont,
                          color: UIColor = primaryText,
                          x: CGFloat = margin,
                          width: CGFloat? = nil,
                          spacingAfter: CGFloat = 6) {
                let w = width ?? (pageWidth - margin * 2)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: color
                ]
                let bounding = text.boundingRect(with: CGSize(width: w, height: 5000),
                                                 options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                 attributes: attrs,
                                                 context: nil)
                ensureSpace(bounding.height + spacingAfter)
                text.draw(with: CGRect(x: x, y: y, width: w, height: bounding.height),
                          options: [.usesLineFragmentOrigin, .usesFontLeading],
                          attributes: attrs,
                          context: nil)
                y += bounding.height + spacingAfter
            }
            
            func drawSeparator() {
                ensureSpace(12)
                let path = UIBezierPath()
                path.move(to: CGPoint(x: margin, y: y))
                path.addLine(to: CGPoint(x: pageWidth - margin, y: y))
                separatorColor.setStroke()
                path.lineWidth = 0.6
                path.stroke()
                y += 12
            }
            
            newPage()
            
            // Header
            drawText(company.name ?? "Company",
                     font: .systemFont(ofSize: 24, weight: .bold),
                     color: primaryText,
                     spacingAfter: 4)
            
            let df = DateFormatter()
            df.dateStyle = .medium
            drawText("Generated \(df.string(from: Date()))",
                     font: .systemFont(ofSize: 11),
                     color: secondaryText,
                     spacingAfter: 16)
            
            drawSeparator()
            
            // Totals
            drawText("SUMMARY",
                     font: .systemFont(ofSize: 13, weight: .semibold),
                     color: secondaryText,
                     spacingAfter: 8)
            drawText("Total Invested:  \(CurrencyFormatter.format(totalInvested, showDecimals: true))",
                     font: .systemFont(ofSize: 13),
                     color: primaryText)
            drawText("Total Returned:  \(CurrencyFormatter.format(totalReturned, showDecimals: true))",
                     font: .systemFont(ofSize: 13),
                     color: primaryText)
            drawText("Net Balance:  \(CurrencyFormatter.formatSigned(totalInvested - totalReturned, showDecimals: true))",
                     font: .systemFont(ofSize: 13, weight: .semibold),
                     color: primaryText)
            y += 8
            drawSeparator()
            
            // Members
            drawText("MEMBERS",
                     font: .systemFont(ofSize: 13, weight: .semibold),
                     color: secondaryText,
                     spacingAfter: 8)
            if members.isEmpty {
                drawText("No members yet.",
                         font: .systemFont(ofSize: 12),
                         color: secondaryText)
            } else {
                for m in members {
                    let inv = CurrencyFormatter.format(m.invested, showDecimals: true)
                    let ret = CurrencyFormatter.format(m.returned, showDecimals: true)
                    let net = m.invested - m.returned
                    let netStr = CurrencyFormatter.formatSigned(net, showDecimals: true)
                    drawText("\(m.name)  —  In: \(inv)  ·  Out: \(ret)  ·  Net: \(netStr)",
                             font: .systemFont(ofSize: 12),
                             color: primaryText,
                             spacingAfter: 4)
                }
            }
            y += 8
            drawSeparator()
            
            // Settlement
            drawText("PARTNERSHIP BALANCE",
                     font: .systemFont(ofSize: 13, weight: .semibold),
                     color: secondaryText,
                     spacingAfter: 8)
            if settlements.isEmpty {
                drawText("All members are settled equally.",
                         font: .systemFont(ofSize: 12),
                         color: accentGreen)
            } else {
                for s in settlements {
                    let amt = CurrencyFormatter.format(s.amount, showDecimals: true)
                    drawText("\(s.from) should give \(s.to)  —  \(amt)",
                             font: .systemFont(ofSize: 12),
                             color: primaryText,
                             spacingAfter: 4)
                }
            }
            y += 8
            drawSeparator()
            
            // Transactions
            drawText("TRANSACTIONS (\(transactions.count))",
                     font: .systemFont(ofSize: 13, weight: .semibold),
                     color: secondaryText,
                     spacingAfter: 8)
            
            if transactions.isEmpty {
                drawText("No transactions recorded yet.",
                         font: .systemFont(ofSize: 12),
                         color: secondaryText)
            } else {
                let shortDF = DateFormatter()
                shortDF.dateStyle = .short
                
                for tx in transactions {
                    ensureSpace(28)
                    let isInvest = tx.type == "invest"
                    let tag = isInvest ? "[IN]  " : "[OUT]  "
                    let amt = CurrencyFormatter.format(tx.amount, showDecimals: true)
                    let member = tx.member?.name ?? "Unknown"
                    let dateStr = shortDF.string(from: tx.date ?? Date())
                    let desc = (tx.itemDescription ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    drawText("\(tag)\(amt)  ·  \(member)  ·  \(dateStr)",
                             font: .systemFont(ofSize: 12, weight: .medium),
                             color: primaryText,
                             spacingAfter: 2)
                    if !desc.isEmpty {
                        drawText(desc,
                                 font: .systemFont(ofSize: 11),
                                 color: secondaryText,
                                 x: margin + 12,
                                 spacingAfter: 8)
                    } else {
                        y += 6
                    }
                }
            }
        }
        
        let safeName = (company.name ?? "Company")
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(safeName)_Summary.pdf")
        
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
