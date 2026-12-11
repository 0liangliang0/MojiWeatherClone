import SwiftUI

struct LifeIndexView: View {
    let indices: [LifeIndex]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.white.opacity(0.8))
                Text("生活指数")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
            }

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(indices) { index in
                    NavigationLink {
                        LifeIndexDetailView(index: index)
                    } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 48, height: 48)
                                Image(systemName: index.type.icon)
                                    .font(.system(size: 22))
                                    .foregroundStyle(.white)
                                    .symbolRenderingMode(.hierarchical)
                            }

                            Text(index.type.rawValue)
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.7))

                            Text(index.description)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(indexColor(index.level))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(18)
    }

    private func indexColor(_ level: Int) -> Color {
        switch level {
        case 1: return Color(hex: "81C784")
        case 2: return Color(hex: "FFD54F")
        case 3: return Color(hex: "FF8A65")
        default: return Color(hex: "E57373")
        }
    }
}

struct LifeIndexDetailView: View {
    let index: LifeIndex

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color(hex: "4A90D9"), Color(hex: "87CEEB")]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: index.type.icon)
                    .font(.system(size: 80))
                    .foregroundStyle(.white)
                    .symbolRenderingMode(.multicolor)

                Text(index.title)
                    .font(.title)
                    .foregroundColor(.white)

                Text(index.description)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)

                Divider()
                    .background(Color.white.opacity(0.3))

                Text(index.detail)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                Spacer()
            }
            .padding(.top, 80)
        }
        .navigationTitle(index.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
