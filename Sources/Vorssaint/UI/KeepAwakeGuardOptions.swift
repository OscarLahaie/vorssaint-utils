// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI

struct KeepAwakeGuardOptions: View {
    let language: AppLanguage
    let compact: Bool
    @AppStorage(DefaultsKey.lockOnLidClose) private var lid = false
    @AppStorage(DefaultsKey.lockWhenIdle) private var idle = false
    @AppStorage(DefaultsKey.idleLockMinutes) private var idleMinutes = 5
    @AppStorage(DefaultsKey.sleepWithoutWiFi) private var wifi = false
    @AppStorage(DefaultsKey.wifiLossMinutes) private var wifiMinutes = 5
    @AppStorage(DefaultsKey.keepAwakePauseWhenLocked) private var pause = false
    @AppStorage(DefaultsKey.keepAwakeMouseJiggleEnabled) private var jiggle = false
    private var fr: Bool { language == .fr }

    var body: some View {
        Group {
            option("lock.laptopcomputer", fr ? "Verrouiller à la fermeture du capot" : "Lock when the lid closes",
                   fr ? "Pour continuer à travailler, active aussi le maintien éveillé capot fermé."
                      : "Also enable closed-lid mode to keep working.", $lid)
                .disabled(pause)
            option("lock", fr ? "Verrouiller après inactivité" : "Lock after inactivity",
                   fr ? "La session se verrouille et le Mac reste éveillé."
                      : "Lock the screen and keep the Mac awake.", $idle)
                .disabled(pause || jiggle)
            if idle { delay($idleMinutes, fr ? "Délai de verrouillage" : "Lock delay") }
            if pause || jiggle {
                Text(pause
                     ? (fr ? "Désactive la pause au verrouillage pour utiliser le verrouillage automatique."
                           : "Turn off pause on lock to enable automatic locking.")
                     : (fr ? "Désactive le mouvement de souris pour verrouiller après inactivité."
                           : "Turn off mouse movement to enable idle locking."))
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            option("wifi.slash", fr ? "Mettre en veille après perte du Wi-Fi" : "Sleep after Wi-Fi loss",
                   fr ? "Si le Wi-Fi ne revient pas, la session se termine et le Mac se met en veille."
                      : "End Keep Awake and sleep if Wi-Fi does not return.", $wifi)
            if wifi { delay($wifiMinutes, fr ? "Délai sans Wi-Fi" : "Wi-Fi grace period") }
        }
    }

    @ViewBuilder private func option(_ icon: String, _ title: String, _ caption: String,
                                     _ value: Binding<Bool>) -> some View {
        if compact {
            HStack(spacing: 7) {
                Image(systemName: icon).foregroundStyle(.secondary).frame(width: 15)
                Text(title).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Toggle(title, isOn: value).labelsHidden().toggleStyle(.switch).controlSize(.mini)
            }
            .font(.system(size: 11, weight: .medium))
            .help(caption)
        } else {
            SettingsRow(symbol: icon, title: title, caption: caption) {
                Toggle(title, isOn: value).labelsHidden()
            }
        }
    }

    private func delay(_ minutes: Binding<Int>, _ title: String) -> some View {
        Stepper(value: minutes, in: 1...240) {
            HStack {
                Text(title)
                Spacer()
                Text("\(minutes.wrappedValue) min").monospacedDigit()
            }
        }
        .font(compact ? .caption : .body)
        .controlSize(.small)
        .padding(.leading, 22)
    }
}
