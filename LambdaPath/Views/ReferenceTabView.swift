import SwiftUI

struct ReferenceTabView: View {
    let onOpenInGhci: (String) -> Void

    @State private var searchQuery: String = ""
    @State private var selectedCategory: CheatSheetCategory? = nil

    private var filteredItems: [CheatSheetItem] {
        CurriculumCatalog.cheatSheetItems.filter { item in
            let matchesCat = selectedCategory == nil || item.category == selectedCategory
            guard matchesCat else { return false }
            let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !q.isEmpty else { return true }
            return item.title.lowercased().contains(q)
                || item.summary.lowercased().contains(q)
                || item.exampleCode.lowercased().contains(q)
                || (item.signature?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        searchBar
                        categoryStrip

                        if filteredItems.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(AppTheme.textSecondary)
                                Text("No matching Haskell reference cards")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text("Try searching for \"foldr\", \"Maybe\", \"fmap\", or \":\".")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            .padding(.vertical, 48)
                        } else {
                            ForEach(filteredItems) { item in
                                referenceCard(item)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 680)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Cheat Sheet")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.textSecondary)
            TextField("Search syntax, Prelude, fmap, >>= ...", text: $searchQuery)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            if !searchQuery.isEmpty {
                Button {
                    searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1.2)
        )
    }

    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                catChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                ForEach(CheatSheetCategory.allCases) { cat in
                    catChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                        selectedCategory = cat
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func catChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.shared.playTap()
            action()
        } label: {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(isSelected ? AppTheme.violet : Color.white)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? AppTheme.violet : AppTheme.border, lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }

    private func referenceCard(_ item: CheatSheetItem) -> some View {
        let tryAction: (() -> Void)? = item.tryInGhci.map { snippet in
            return { onOpenInGhci(snippet) }
        }

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                Text(item.category.rawValue.uppercased())
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.violet)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.subtleSurface)
                    .clipShape(Capsule())

                Text(item.title)
                    .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer(minLength: 0)
            }

            if let sig = item.signature {
                Text(sig)
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.violetDeep)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.subtleSurface.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }

            Text(item.summary)
                .font(.system(size: 13.5, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(2)

            HaskellCodeView(
                code: item.exampleCode,
                title: "Reference.hs",
                output: item.exampleOutput,
                onTryInGhci: tryAction
            )
        }
        .atelierCard(cornerRadius: 20, padding: 15)
    }
}
