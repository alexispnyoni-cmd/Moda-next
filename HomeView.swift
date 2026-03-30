//
//  HomeView.swift
//  Moda
//

import SwiftUI
import UIKit

struct HomeView: View {

    @EnvironmentObject private var store: AppStore

    @State private var showAddGarmentSheet = false
    @State private var showMenu = false

    @State private var savedLook = GeneratedLook()
    @State private var hiddenGemsLook = GeneratedLook()
    @State private var wideLeftLook = GeneratedLook()
    @State private var wideRightLook = GeneratedLook()

    @State private var didGenerateLooks = false

    private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    var body: some View {
        ZStack(alignment: .leading) {
            pearlBackground
                .ignoresSafeArea()

            Group {
                if isPad {
                    ipadLayout
                } else {
                    iphoneLayout
                }
            }
            .offset(x: showMenu ? (isPad ? 240 : 185) : 0)
            .scaleEffect(showMenu ? 0.97 : 1, anchor: .leading)
            .animation(.spring(response: 0.34, dampingFraction: 0.86), value: showMenu)
            .disabled(showMenu)

            if showMenu {
                Color.black.opacity(0.12)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showMenu = false
                        }
                    }

                sideMenu
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showAddGarmentSheet) {
            NavigationStack {
                AddGarmentView(onSave: { garment in
                    store.addGarment(garment)
                    showAddGarmentSheet = false
                    regenerateLooks()
                })
            }
        }
        .onAppear {
            if !didGenerateLooks {
                didGenerateLooks = true
                regenerateLooks()
            }
        }
    }

    // MARK: - iPhone Layout

    private var iphoneLayout: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                phoneTopControls
                phoneTopCarousel
                phoneHeroCard
                phoneSectionHeader("Suggestions")
                phoneTopSuggestionGrid
                phoneSectionHeader("Suggestions")
                phoneBottomWideSuggestionBoard

                Spacer(minLength: 110)
            }
            .frame(maxWidth: 430)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 110)
        }
        .safeAreaInset(edge: .bottom) {
            phoneFloatingAddButton
        }
    }

    // MARK: - iPad Layout

    private var ipadLayout: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                ipadTopControls
                ipadTopCarousel

                HStack(alignment: .top, spacing: 22) {
                    ipadHeroCard
                    ipadRightFeatureColumn
                }

                ipadSectionHeader("Suggestions")
                ipadTopSuggestionGrid
                ipadSectionHeader("Suggestions")
                ipadBottomWideSuggestionBoard

                Spacer(minLength: 140)
            }
            .frame(maxWidth: 980)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 34)
            .padding(.top, 20)
            .padding(.bottom, 120)
        }
        .safeAreaInset(edge: .bottom) {
            ipadFloatingAddButton
        }
    }

    // MARK: - Background

    private var pearlBackground: some View {
        ZStack {
            Color(red: 0.93, green: 0.93, blue: 0.94)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.55),
                    Color(red: 0.88, green: 0.88, blue: 0.90).opacity(0.45),
                    Color.white.opacity(0.38),
                    Color(red: 0.84, green: 0.84, blue: 0.88).opacity(0.32)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    Color.white.opacity(0.28),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 20,
                endRadius: 500
            )

            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    for i in 0..<16 {
                        let x = (sin(t * 0.08 + Double(i) * 0.9) * 0.5 + 0.5) * size.width
                        let y = (cos(t * 0.06 + Double(i) * 1.4) * 0.5 + 0.5) * size.height
                        let rect = CGRect(x: x, y: y, width: 140, height: 140)
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .radialGradient(
                                Gradient(colors: [
                                    .white.opacity(0.08),
                                    .white.opacity(0.02),
                                    .clear
                                ]),
                                center: CGPoint(x: x + 70, y: y + 70),
                                startRadius: 4,
                                endRadius: 70
                            )
                        )
                    }
                }
            }
            .blur(radius: 14)
        }
    }

    // MARK: - Phone Top

    private var phoneTopControls: some View {
        ZStack {
            HStack {
                Spacer()

                HStack(spacing: 12) {
                    Button {
                        // reserved
                    } label: {
                        Image(systemName: "bubble.left")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundStyle(.primary.opacity(0.82))
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation {
                            showMenu.toggle()
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundStyle(.primary.opacity(0.82))
                    }
                    .buttonStyle(.plain)
                }
            }

            phoneLogoBadge
        }
    }

    private var phoneLogoBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(0.22))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.48), lineWidth: 1)
                )
                .shadow(color: .white.opacity(0.4), radius: 6, x: -1.5, y: -1.5)
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                .frame(width: 150, height: 46)

            if let image = UIImage(named: "ModaLogo") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 92, height: 24)
                    .opacity(0.92)
            } else {
                Text("MODA")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private var phoneTopCarousel: some View {
        GeometryReader { _ in
            let tileSize: CGFloat = 82
            let spacing: CGFloat = 10
            let sequence = carouselSequence
            let singleSetWidth =
                CGFloat(sequence.count) * tileSize +
                CGFloat(max(sequence.count - 1, 0)) * spacing

            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let speed: CGFloat = 14
                let time = timeline.date.timeIntervalSinceReferenceDate
                let rawOffset = CGFloat(time) * speed
                let wrappedOffset = rawOffset.truncatingRemainder(dividingBy: singleSetWidth + spacing)

                HStack(spacing: spacing) {
                    carouselRow(sequence: sequence, tileSize: tileSize, spacing: spacing)
                    carouselRow(sequence: sequence, tileSize: tileSize, spacing: spacing)
                }
                .offset(x: -wrappedOffset)
                .padding(.horizontal, 6)
            }
        }
        .frame(height: 90)
    }

    private var phoneHeroCard: some View {
        ZStack {
            glassPanel(cornerRadius: 28)

            VStack(spacing: 18) {
                Text("What are we\nwearing today?")
                    .font(.system(size: 28, weight: .regular, design: .serif))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 12) {
                    NavigationLink {
                        StyleMeView()
                    } label: {
                        heroButton(title: "Style Me", system: "sparkles", fontSize: 14)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        AvatarMoodboardView()
                    } label: {
                        heroButton(title: "Moodboard", system: "person.crop.square", fontSize: 14)
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 24)
        }
    }

    private func phoneSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 24, weight: .regular))
            .foregroundStyle(.primary.opacity(0.92))
            .padding(.top, 4)
    }

    private var phoneTopSuggestionGrid: some View {
        HStack(spacing: 14) {
            premiumSuggestionCard(
                title: "Saved look",
                look: savedLook,
                topRightSystem: "bookmark.fill",
                bottomRightSystem: "bookmark",
                compact: true
            )

            premiumSuggestionCard(
                title: "Using hidden gems",
                look: hiddenGemsLook,
                topRightSystem: "sparkles",
                bottomRightSystem: "sun.max",
                compact: true
            )
        }
    }

    private var phoneBottomWideSuggestionBoard: some View {
        ZStack(alignment: .bottom) {
            glassPanel(cornerRadius: 28)

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    wideOutfitMiniBoard(for: wideLeftLook, compact: true)
                    wideOutfitMiniBoard(for: wideRightLook, compact: true)
                }
            }
            .padding(12)

            oversizedAddButton(size: 84, icon: 34)
                .offset(y: 26)
        }
        .padding(.bottom, 26)
        .frame(height: 200)
    }

    private var phoneFloatingAddButton: some View {
        HStack {
            Spacer()

            Button {
                showAddGarmentSheet = true
            } label: {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.26))
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(.white.opacity(0.42), lineWidth: 1)
                        )
                        .frame(width: 72, height: 72)
                        .shadow(color: .white.opacity(0.38), radius: 6, x: -1, y: -1)
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(.primary.opacity(0.9))
                }
            }
            .buttonStyle(.plain)
            .padding(.trailing, 18)
            .padding(.bottom, 8)
        }
        .background(Color.clear)
    }

    // MARK: - iPad Top

    private var ipadTopControls: some View {
        ZStack {
            HStack {
                Spacer()

                HStack(spacing: 16) {
                    Button {
                        // reserved
                    } label: {
                        Image(systemName: "bubble.left")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(.primary.opacity(0.82))
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation {
                            showMenu.toggle()
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 24, weight: .regular))
                            .foregroundStyle(.primary.opacity(0.82))
                    }
                    .buttonStyle(.plain)
                }
            }

            ipadLogoBadge
        }
    }

    private var ipadLogoBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white.opacity(0.22))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(.white.opacity(0.48), lineWidth: 1)
                )
                .shadow(color: .white.opacity(0.4), radius: 7, x: -1.5, y: -1.5)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .frame(width: 220, height: 66)

            if let image = UIImage(named: "ModaLogo") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 138, height: 36)
                    .opacity(0.92)
            } else {
                Text("MODA")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private var ipadTopCarousel: some View {
        GeometryReader { _ in
            let tileSize: CGFloat = 112
            let spacing: CGFloat = 14
            let sequence = carouselSequence
            let singleSetWidth =
                CGFloat(sequence.count) * tileSize +
                CGFloat(max(sequence.count - 1, 0)) * spacing

            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let speed: CGFloat = 18
                let time = timeline.date.timeIntervalSinceReferenceDate
                let rawOffset = CGFloat(time) * speed
                let wrappedOffset = rawOffset.truncatingRemainder(dividingBy: singleSetWidth + spacing)

                HStack(spacing: spacing) {
                    carouselRow(sequence: sequence, tileSize: tileSize, spacing: spacing)
                    carouselRow(sequence: sequence, tileSize: tileSize, spacing: spacing)
                }
                .offset(x: -wrappedOffset)
                .padding(.horizontal, 10)
            }
        }
        .frame(height: 122)
    }

    private var ipadHeroCard: some View {
        ZStack {
            glassPanel(cornerRadius: 34)

            VStack(spacing: 22) {
                Text("What are we\nwearing today?")
                    .font(.system(size: 46, weight: .regular, design: .serif))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 14) {
                    NavigationLink {
                        StyleMeView()
                    } label: {
                        heroButton(title: "Style Me", system: "sparkles", fontSize: 18)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        AvatarMoodboardView()
                    } label: {
                        heroButton(title: "Moodboard", system: "person.crop.square", fontSize: 18)
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 28)
        }
        .frame(maxWidth: .infinity, minHeight: 255)
    }

    private var ipadRightFeatureColumn: some View {
        VStack(spacing: 18) {
            ZStack {
                glassPanel(cornerRadius: 30)

                VStack(alignment: .leading, spacing: 14) {
                    Text("Quick picks")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.primary.opacity(0.88))

                    NavigationLink {
                        ClosetView()
                    } label: {
                        featureMiniButton("Closet", system: "hanger")
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        PlannerView()
                    } label: {
                        featureMiniButton("Planner", system: "calendar")
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        AvatarMoodboardView()
                    } label: {
                        featureMiniButton("Moodboard", system: "person.crop.square")
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 0)
                }
                .padding(22)
            }
            .frame(width: 250, height: 255)
        }
    }

    private func ipadSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 30, weight: .regular))
            .foregroundStyle(.primary.opacity(0.92))
            .padding(.top, 2)
    }

    private var ipadTopSuggestionGrid: some View {
        HStack(spacing: 20) {
            premiumSuggestionCard(
                title: "Saved look",
                look: savedLook,
                topRightSystem: "bookmark.fill",
                bottomRightSystem: "bookmark",
                compact: false
            )

            premiumSuggestionCard(
                title: "Using hidden gems",
                look: hiddenGemsLook,
                topRightSystem: "sparkles",
                bottomRightSystem: "sun.max",
                compact: false
            )
        }
    }

    private var ipadBottomWideSuggestionBoard: some View {
        ZStack(alignment: .bottom) {
            glassPanel(cornerRadius: 34)

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 18) {
                    wideOutfitMiniBoard(for: wideLeftLook, compact: false)
                    wideOutfitMiniBoard(for: wideRightLook, compact: false)
                }
            }
            .padding(16)

            oversizedAddButton(size: 112, icon: 44)
                .offset(y: 32)
        }
        .padding(.bottom, 34)
        .frame(height: 320)
    }

    private var ipadFloatingAddButton: some View {
        HStack {
            Spacer()

            Button {
                showAddGarmentSheet = true
            } label: {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.26))
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(.white.opacity(0.42), lineWidth: 1)
                        )
                        .frame(width: 88, height: 88)
                        .shadow(color: .white.opacity(0.38), radius: 6, x: -1, y: -1)
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

                    Image(systemName: "plus")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(.primary.opacity(0.9))
                }
            }
            .buttonStyle(.plain)
            .padding(.trailing, 24)
            .padding(.bottom, 10)
        }
        .background(Color.clear)
    }

    // MARK: - Shared Pieces

    @ViewBuilder
    private func carouselRow(sequence: [CarouselItem], tileSize: CGFloat, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            ForEach(Array(sequence.enumerated()), id: \.offset) { _, item in
                switch item {
                case .logo:
                    carouselLogoTile(tileSize: tileSize)
                case .garment(let garment):
                    carouselGarmentTile(garment, tileSize: tileSize)
                }
            }
        }
    }

    private func carouselLogoTile(tileSize: CGFloat) -> some View {
        ZStack {
            glassTile(width: tileSize, height: tileSize, radius: 18)

            if let image = UIImage(named: "ModaLogo") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: tileSize * 0.62, height: tileSize * 0.62)
                    .opacity(0.92)
            } else {
                Text("MODA")
                    .font(.system(size: tileSize * 0.22, weight: .light))
                    .foregroundStyle(.white.opacity(0.82))
            }
        }
    }

    private func carouselGarmentTile(_ garment: Garment, tileSize: CGFloat) -> some View {
        ZStack {
            glassTile(width: tileSize, height: tileSize, radius: 18)

            if let image = garmentImage(for: garment) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: tileSize * 0.62, height: tileSize * 0.62)
                    .shadow(color: .white.opacity(0.22), radius: 6, x: 0, y: 0)
                    .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
            }
        }
    }

    private func heroButton(title: String, system: String, fontSize: CGFloat) -> some View {
        HStack(spacing: 8) {
            Image(systemName: system)
            Text(title)
        }
        .font(.system(size: fontSize, weight: .medium))
        .foregroundStyle(.primary.opacity(0.85))
        .padding(.horizontal, fontSize > 16 ? 22 : 18)
        .padding(.vertical, fontSize > 16 ? 14 : 12)
        .background(
            Capsule()
                .fill(.white.opacity(0.32))
                .background(.ultraThinMaterial, in: Capsule())
        )
        .overlay(
            Capsule()
                .strokeBorder(.white.opacity(0.42), lineWidth: 1)
        )
        .shadow(color: .white.opacity(0.32), radius: 5, x: -1, y: -1)
        .shadow(color: .black.opacity(0.05), radius: 7, x: 0, y: 2)
    }

    private func featureMiniButton(_ title: String, system: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: system)
            Text(title)
            Spacer()
        }
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(.primary.opacity(0.86))
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(0.16))
        )
    }

    private func premiumSuggestionCard(
        title: String,
        look: GeneratedLook,
        topRightSystem: String,
        bottomRightSystem: String,
        compact: Bool
    ) -> some View {
        ZStack {
            glassPanel(cornerRadius: compact ? 24 : 28)

            VStack(alignment: .leading, spacing: compact ? 10 : 12) {
                ZStack(alignment: .topTrailing) {
                    outfitBoard(for: look)
                    glassIconCircle(system: topRightSystem, small: compact ? false : false)
                        .padding(10)
                }

                HStack {
                    Text(title)
                        .font(.system(size: compact ? 14 : 18, weight: .medium))
                        .foregroundStyle(.primary.opacity(0.88))
                        .lineLimit(2)

                    Spacer()

                    glassIconCircle(system: bottomRightSystem, small: true)
                }
            }
            .padding(10)
        }
        .aspectRatio(compact ? 0.82 : 0.84, contentMode: .fit)
    }

    private func wideOutfitMiniBoard(for look: GeneratedLook, compact: Bool) -> some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: compact ? 20 : 24, style: .continuous)
                .fill(.white.opacity(0.20))
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: compact ? 20 : 24, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: compact ? 20 : 24, style: .continuous)
                        .strokeBorder(.white.opacity(0.36), lineWidth: 1)
                )

            outfitBoard(for: look)
                .padding(10)

            glassIconCircle(system: "bookmark.fill", small: false)
                .padding(10)
        }
    }

    private func outfitBoard(for look: GeneratedLook) -> some View {
        let dict = Dictionary(uniqueKeysWithValues: store.garments.map { ($0.id, $0) })

        return GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                if let outerwearID = look.outerwearID,
                   let garment = dict[outerwearID],
                   let image = garmentImage(for: garment) {
                    boardImage(image, width: w * 0.40)
                        .position(x: w * 0.33, y: h * 0.37)
                }

                if let topID = look.topID,
                   let garment = dict[topID],
                   let image = garmentImage(for: garment) {
                    boardImage(image, width: w * 0.34)
                        .position(x: w * 0.33, y: h * 0.36)
                }

                if let dressID = look.dressID,
                   let garment = dict[dressID],
                   let image = garmentImage(for: garment) {
                    boardImage(image, width: w * 0.40)
                        .position(x: w * 0.50, y: h * 0.42)
                }

                if let bottomID = look.bottomID,
                   let garment = dict[bottomID],
                   let image = garmentImage(for: garment) {
                    boardImage(image, width: w * 0.26)
                        .position(x: w * 0.68, y: h * 0.42)
                }

                if let shoesID = look.shoesID,
                   let garment = dict[shoesID],
                   let image = garmentImage(for: garment) {
                    HStack(spacing: 6) {
                        boardImage(image, width: w * 0.18)
                        boardImage(image, width: w * 0.18)
                            .scaleEffect(x: -1)
                    }
                    .position(x: w * 0.32, y: h * 0.78)
                }

                if let accessoryID = look.accessoryID,
                   let garment = dict[accessoryID],
                   let image = garmentImage(for: garment) {
                    boardImage(image, width: w * 0.18)
                        .position(x: w * 0.78, y: h * 0.28)
                }
            }
        }
    }

    private func boardImage(_ image: UIImage, width: CGFloat) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .shadow(color: .white.opacity(0.28), radius: 8, x: 0, y: 0)
            .shadow(color: .black.opacity(0.09), radius: 10, x: 0, y: 4)
    }

    private func oversizedAddButton(size: CGFloat, icon: CGFloat) -> some View {
        Button {
            showAddGarmentSheet = true
        } label: {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.28))
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(.white.opacity(0.42), lineWidth: 1)
                    )
                    .frame(width: size, height: size)
                    .shadow(color: .white.opacity(0.34), radius: 6, x: -1, y: -1)
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

                Image(systemName: "plus")
                    .font(.system(size: icon, weight: .light))
                    .foregroundStyle(.primary.opacity(0.9))
            }
        }
        .buttonStyle(.plain)
    }

    private var sideMenu: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.white.opacity(0.28))
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(.white.opacity(0.42), lineWidth: 1)
                )
                .shadow(color: .white.opacity(0.36), radius: 5, x: -1, y: -1)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 14) {
                if isPad {
                    ipadLogoBadge
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    phoneLogoBadge
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                menuLink("Home", system: "house") { HomeView() }
                menuLink("Closet", system: "hanger") { ClosetView() }
                menuLink("Style Me", system: "sparkles") { StyleMeView() }
                menuLink("Moodboard", system: "person.crop.square") { AvatarMoodboardView() }
                menuLink("Planner", system: "calendar") { PlannerView() }
                menuLink("Inspo", system: "photo.on.rectangle") { ModaPlaceholderPage(title: "Inspo") }

                Spacer()
            }
            .padding(18)
        }
        .frame(width: isPad ? 320 : 280)
        .frame(maxHeight: .infinity)
        .padding(.leading, 10)
        .padding(.vertical, 10)
    }

    private func menuLink<Destination: View>(
        _ title: String,
        system: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: system)
                    .frame(width: 20)

                Text(title)
                    .font(.system(size: 16, weight: .medium))

                Spacer()
            }
            .foregroundStyle(.primary.opacity(0.88))
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.white.opacity(0.16))
            )
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded {
            withAnimation {
                showMenu = false
            }
        })
    }

    private func glassPanel(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.white.opacity(0.20))
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.40), lineWidth: 1)
            )
            .shadow(color: .white.opacity(0.32), radius: 5, x: -1, y: -1)
            .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func glassTile(width: CGFloat, height: CGFloat, radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.white.opacity(0.22))
            .background(
                .ultraThinMaterial,
                in: RoundedRectangle(cornerRadius: radius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(.white.opacity(0.42), lineWidth: 1)
            )
            .shadow(color: .white.opacity(0.28), radius: 4, x: -1, y: -1)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
            .frame(width: width, height: height)
    }

    private func glassIconCircle(system: String, small: Bool = false) -> some View {
        let size: CGFloat = small ? (isPad ? 28 : 24) : (isPad ? 40 : 34)

        return ZStack {
            Circle()
                .fill(.white.opacity(0.30))
                .background(.ultraThinMaterial, in: Circle())
                .overlay(
                    Circle()
                        .strokeBorder(.white.opacity(0.42), lineWidth: 1)
                )
                .frame(width: size, height: size)

            Image(systemName: system)
                .font(.system(size: small ? 10 : 13, weight: .medium))
                .foregroundStyle(.primary.opacity(0.82))
        }
    }

    // MARK: - Data

    private enum CarouselItem {
        case logo
        case garment(Garment)
    }

    private var carouselSequence: [CarouselItem] {
        let garments = Array(store.garments.prefix(6))
        guard !garments.isEmpty else {
            return [.logo, .logo, .logo, .logo]
        }
        return [.logo] + garments.map { .garment($0) }
    }

    private func regenerateLooks() {
        guard !store.garments.isEmpty else {
            savedLook = GeneratedLook()
            hiddenGemsLook = GeneratedLook()
            wideLeftLook = GeneratedLook()
            wideRightLook = GeneratedLook()
            return
        }

        let season = OutfitGeneratorEngine.currentSeason()

        var seen = Set<String>()
        var looks: [GeneratedLook] = []

        for _ in 0..<24 {
            let look = OutfitGeneratorEngine.generate(
                garments: store.garments,
                wearLog: store.wearLog,
                locks: SlotLocks(),
                current: nil,
                mood: nil,
                season: season
            )

            let ids = look.allGarmentIDs
            guard !ids.isEmpty else { continue }

            let key = ids.map(\.uuidString).sorted().joined(separator: "|")
            guard !seen.contains(key) else { continue }

            seen.insert(key)
            looks.append(look)

            if looks.count >= 4 { break }
        }

        savedLook = looks.indices.contains(0) ? looks[0] : GeneratedLook()
        hiddenGemsLook = looks.indices.contains(1) ? looks[1] : GeneratedLook()
        wideLeftLook = looks.indices.contains(2) ? looks[2] : savedLook
        wideRightLook = looks.indices.contains(3) ? looks[3] : hiddenGemsLook
    }

    private func garmentImage(for garment: Garment) -> UIImage? {
        guard let filename = garment.imageFilename else { return nil }
        return ImageStore.load(filename)
    }
}

private struct ModaPlaceholderPage: View {
    let title: String

    var body: some View {
        ZStack {
            Color(red: 0.94, green: 0.94, blue: 0.94)
                .ignoresSafeArea()

            Text(title)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.primary)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
