import SwiftUI
import UIKit

struct ConfigurationView: View {
    @ObservedObject var viewModel: RelocViewModel
    @Environment(\.openURL) private var openURL
    @State private var copiedPrefsURL = false
    @State private var showProxyRulesSheet = false
    @State private var sharedFileItem: SharedFileItem?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $viewModel.intervalSeconds, in: 1.0...10.0, step: 0.5) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("NMEA 发送间隔")
                                    .lineLimit(1)
                                Text(String(format: "%.1f 秒", viewModel.intervalSeconds))
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(RelocTheme.accent)
                            }
                        } icon: {
                            SettingsIconBadge(systemName: "timer", color: RelocTheme.accent)
                        }
                    }

                    Picker(selection: $viewModel.durationSeconds) {
                        Text(L10n.tr("settings.duration.continuous")).tag(0.0)
                        Text(L10n.format("settings.duration.seconds", 60)).tag(60.0)
                        Text(L10n.format("settings.duration.seconds", 180)).tag(180.0)
                        Text(L10n.format("settings.duration.seconds", 600)).tag(600.0)
                        Text(L10n.format("settings.duration.seconds", 1800)).tag(1800.0)
                        Text(L10n.format("settings.duration.hours", 1)).tag(3600.0)
                        Text(L10n.format("settings.duration.hours", 2)).tag(7200.0)
                        Text(L10n.format("settings.duration.hours", 4)).tag(14400.0)
                        Text(L10n.format("settings.duration.hours", 8)).tag(28800.0)
                    } label: {
                        Label {
                            Text(L10n.tr("settings.duration"))
                        } icon: {
                            SettingsIconBadge(systemName: "hourglass", color: RelocTheme.accent)
                        }
                    }

                    Toggle(isOn: $viewModel.gcj02CorrectionEnabled) {
                        Label {
                            Text(L10n.tr("settings.gcj02"))
                        } icon: {
                            SettingsIconBadge(systemName: "globe.asia.australia.fill", color: RelocTheme.emerald)
                        }
                    }

                    Toggle(isOn: $viewModel.microJitterEnabled) {
                        Label {
                            Text(L10n.tr("settings.micro_jitter"))
                        } icon: {
                            SettingsIconBadge(systemName: "dot.radiowaves.left.and.right", color: RelocTheme.amber)
                        }
                    }

                    Toggle(isOn: $viewModel.backgroundLocationIndicatorEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L10n.tr("settings.dynamic_island.title"))
                                Text(
                                    viewModel.backgroundLocationIndicatorEnabled
                                        ? L10n.tr("settings.dynamic_island.on_hint")
                                        : (viewModel.isAlwaysLocationAuthorized
                                            ? L10n.tr("settings.dynamic_island.off_ready")
                                            : L10n.tr("settings.dynamic_island.off_need_always"))
                                )
                                .font(.caption)
                                .foregroundStyle(
                                    !viewModel.backgroundLocationIndicatorEnabled && !viewModel.isAlwaysLocationAuthorized
                                        ? RelocTheme.amber
                                        : .secondary
                                )
                            }
                        } icon: {
                            SettingsIconBadge(systemName: "platter.filled.top.iphone", color: RelocTheme.accent)
                        }
                    }

                    Picker(selection: $viewModel.refreshCountdownPreset) {
                        ForEach(RefreshCountdownPreset.allCases) { preset in
                            Text(preset.title).tag(preset)
                        }
                    } label: {
                        Label {
                            Text(L10n.tr("settings.refresh_countdown.title"))
                        } icon: {
                            SettingsIconBadge(systemName: "clock.arrow.circlepath", color: RelocTheme.amber)
                        }
                    }

                    Button {
                        RelocTheme.hapticLight()
                        showProxyRulesSheet = true
                    } label: {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.tr("settings.proxy_rules.title"))
                                        .foregroundStyle(.primary)
                                    Text(L10n.tr("settings.proxy_rules.subtitle"))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                SettingsIconBadge(systemName: "shield.lefthalf.filled", color: RelocTheme.emerald)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .tint(.primary)

                    HStack(spacing: 10) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L10n.tr("settings.background_mode.title"))
                                Text(
                                    viewModel.isAlwaysLocationAuthorized
                                        ? L10n.tr("settings.background_mode.always")
                                        : L10n.tr("settings.background_mode.upgrade_hint")
                                )
                                .font(.caption)
                                .foregroundStyle(viewModel.isAlwaysLocationAuthorized ? .secondary : RelocTheme.amber)
                            }
                        } icon: {
                            SettingsIconBadge(
                                systemName: "bolt.shield.fill",
                                color: viewModel.isAlwaysLocationAuthorized ? RelocTheme.emerald : RelocTheme.amber
                            )
                        }
                        Spacer()
                        if !viewModel.isAlwaysLocationAuthorized {
                            Button(L10n.tr("settings.background_mode.action")) {
                                viewModel.openAppSettings()
                            }
                            .font(.caption.weight(.semibold))
                            .buttonStyle(.borderless)
                            .foregroundStyle(RelocTheme.accent)
                        }
                    }
                } header: {
                    Text(L10n.tr("settings.section.location"))
                } footer: {
                    Text(L10n.tr("settings.background_mode.footer"))
                }

                Section {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.tr("intent.start_favorite.title"))
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("settings.shortcuts.start_summary"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        SettingsIconBadge(systemName: "location.north.circle.fill", color: RelocTheme.accent)
                    }

                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.tr("intent.start_route.title"))
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("settings.shortcuts.route_summary"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        SettingsIconBadge(systemName: "point.filled.topleft.down.curvedto.point.bottomright.up", color: RelocTheme.emerald)
                    }

                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.tr("intent.start_coord.title"))
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("settings.shortcuts.coord_summary"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        SettingsIconBadge(systemName: "number.circle.fill", color: RelocTheme.emerald)
                    }

                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.tr("intent.stop.title"))
                                .font(.subheadline.weight(.semibold))
                            Text(L10n.tr("settings.shortcuts.stop_summary"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        SettingsIconBadge(systemName: "stop.circle.fill", color: RelocTheme.crimson)
                    }

                    Button {
                        if let url = URL(string: "shortcuts://") {
                            openURL(url)
                        }
                    } label: {
                        HStack {
                            Label {
                                Text(L10n.tr("settings.shortcuts.open_app"))
                                    .foregroundStyle(.primary)
                            } icon: {
                                SettingsIconBadge(systemName: "square.stack.3d.up.fill", color: RelocTheme.accent)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.forward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }

                    Button {
                        UIPasteboard.general.string = "prefs:root=Privacy&path=LOCATION"
                        RelocTheme.hapticLight()
                        copiedPrefsURL = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                            copiedPrefsURL = false
                        }
                    } label: {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.tr("settings.shortcuts.copy_prefs_title"))
                                        .foregroundStyle(.primary)
                                    Text("prefs:root=Privacy&path=LOCATION")
                                        .font(.caption.monospaced())
                                        .foregroundStyle(.secondary)
                                        .environment(\.layoutDirection, .leftToRight)
                                }
                            } icon: {
                                SettingsIconBadge(systemName: "link", color: RelocTheme.accent)
                            }
                            Spacer()
                            if copiedPrefsURL {
                                Text(L10n.tr("settings.shortcuts.copied"))
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(RelocTheme.emerald)
                            } else {
                                Image(systemName: "doc.on.doc")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                } header: {
                    Text(L10n.tr("settings.section.shortcuts"))
                } footer: {
                    Text(L10n.tr("settings.shortcuts.footer"))
                }

                Section {
                    Picker(selection: $viewModel.appLanguage) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    } label: {
                        Label {
                            Text(L10n.tr("settings.language"))
                        } icon: {
                            SettingsIconBadge(systemName: "character.bubble.fill", color: RelocTheme.accent)
                        }
                    }

                    Picker(selection: $viewModel.appearanceMode) {
                        ForEach(AppAppearanceMode.allCases) { m in
                            Text(m.title).tag(m)
                        }
                    } label: {
                        Label {
                            Text(L10n.tr("settings.appearance"))
                        } icon: {
                            SettingsIconBadge(systemName: "circle.lefthalf.filled", color: RelocTheme.emerald)
                        }
                    }

                    Picker(selection: $viewModel.mapSource) {
                        ForEach(MapSource.allCases) { src in
                            Text(src.title).tag(src)
                        }
                    } label: {
                        Label {
                            Text(L10n.tr("settings.map_source"))
                        } icon: {
                            SettingsIconBadge(systemName: "globe.americas.fill", color: RelocTheme.accent)
                        }
                    }

                    if viewModel.mapSource == .appleNative {
                        Picker(selection: $viewModel.mapStyle) {
                            ForEach(MapDisplayStyle.allCases) { s in
                                Text(s.title).tag(s)
                            }
                        } label: {
                            Label {
                                Text(L10n.tr("settings.apple_map_style"))
                            } icon: {
                                SettingsIconBadge(systemName: "map.fill", color: RelocTheme.accent)
                            }
                        }
                    }
                } header: {
                    Text(L10n.tr("settings.section.appearance"))
                } footer: {
                    Text(L10n.tr("settings.appearance.footer"))
                }
                Section {
                    Button {
                        RelocTheme.hapticLight()
                        if let url = viewModel.exportBackupArchive() {
                            sharedFileItem = SharedFileItem(url: url)
                        }
                    } label: {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.tr("backup.action.export"))
                                        .foregroundStyle(.primary)
                                    Text(L10n.format("backup.export.summary", viewModel.favorites.count, viewModel.savedRoutes.count))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                SettingsIconBadge(systemName: "square.and.arrow.up", color: RelocTheme.accent)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .tint(.primary)

                    Button {
                        RelocTheme.hapticLight()
                        RelocDocumentPicker.present(kind: .backupOrGPX) { url in
                            if viewModel.importDataFile(from: url) {
                                RelocTheme.hapticSuccess()
                            }
                        }
                    } label: {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(L10n.tr("backup.action.import_any"))
                                        .foregroundStyle(.primary)
                                    Text(L10n.tr("backup.import.subtitle"))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                SettingsIconBadge(systemName: "square.and.arrow.down", color: RelocTheme.emerald)
                            }
                            Spacer()
                            Image(systemName: "chevron.forward")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .tint(.primary)
                } header: {
                    Text(L10n.tr("settings.section.backup"))
                } footer: {
                    Text(L10n.tr("settings.backup.footer"))
                }

                Section {
                    Toggle(isOn: $viewModel.autoFuzzyOnStartEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("启动时自动模糊落点")
                                Text("点击开始定位或收藏/快捷指令时，自动在周围随机偏移")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            SettingsIconBadge(systemName: "scope", color: RelocTheme.accent)
                        }
                    }

                    if viewModel.autoFuzzyOnStartEnabled {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("自动模糊半径")
                                    .font(.subheadline)
                                Spacer()
                                Text("0–\(Int(viewModel.autoFuzzyRadiusMeters.rounded())) m")
                                    .font(.subheadline.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(RelocTheme.accent)
                            }
                            Slider(value: $viewModel.autoFuzzyRadiusMeters, in: 0...50, step: 1)
                                .tint(RelocTheme.accent)
                        }
                        .padding(.vertical, 2)
                    }

                    Toggle(isOn: $viewModel.lockLossNotificationEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("后台脱锁 / 断线通知提醒")
                                Text("切后台时若定位意外脱锁或断开，立即弹通知提醒")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            SettingsIconBadge(systemName: "bell.badge.fill", color: RelocTheme.amber)
                        }
                    }
                } header: {
                    Text("模糊定位与后台提醒")
                }
            }
            .scrollContentBackground(.hidden)
            .background(RelocTheme.canvas)
            .tint(RelocTheme.accent)
            .environment(\.defaultMinListRowHeight, 52)
            .navigationTitle(L10n.tr("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $sharedFileItem) { item in
                ActivityShareSheet(url: item.url)
            }
            .sheet(isPresented: $showProxyRulesSheet) {
                AntiSnapbackRulesSheet()
            }
        }
    }
}
