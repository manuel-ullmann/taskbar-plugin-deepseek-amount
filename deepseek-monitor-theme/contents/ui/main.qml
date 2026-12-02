import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC

PlasmoidItem {
    id: root

    property string balance: "no Conn,"
    property string spent: "–"
    property string status: "no Conn,"
    property bool busy: false
    property var current: ({})
    property string lastKey: ""

    // Plasma's own text color for this widget. Kirigami.Theme follows the
    // currently active Plasma color scheme and is re-evaluated automatically
    // on every light/dark switch (including time based switching), so the
    // amount follows the taskbar without any polling.
    readonly property color systemTextColor: Kirigami.Theme.textColor

    // Light text means a dark background and therefore the dark theme. The
    // background color is only used as a fallback because panels can use a
    // different Plasma color group than the window background.
    readonly property bool darkTheme: {
        if (systemTextColor.a > 0)
            return systemTextColor.computeLuminance() > 0.5
        return Kirigami.Theme.backgroundColor.computeLuminance() < 0.5
    }

    readonly property color lightAmountColor: validColor(
        Plasmoid.configuration.lightAmountColor, "#000000")
    readonly property color darkAmountColor: validColor(
        Plasmoid.configuration.darkAmountColor, "#FFFFFF")

    readonly property color alertColor: "#e53935"

    // Text color only follows the light/dark theme (or the manual override).
    // The limit warning is not drawn with the text color anymore.
    property color taskbarAmountColor: {
        switch (Number(Plasmoid.configuration.amountColorMode)) {
        case 1: return lightAmountColor
        case 2: return darkAmountColor
        default: return darkTheme ? darkAmountColor : lightAmountColor
        }
    }

    readonly property bool limitReached: isRedThresholdReached()

    // Background of the taskbar element: transparent normally, red as soon as
    // the USD amount drops to or below the configured limit.
    readonly property color taskbarBackgroundColor: limitReached
        ? alertColor : "transparent"

    // Keep the amount readable while the red warning background is shown.
    readonly property color taskbarTextColor: limitReached
        ? "#ffffff" : taskbarAmountColor

    function validColor(value, fallback) {
        const text = String(value || "").trim()
        return /^#(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(text) ? text : fallback
    }

    function isRedThresholdReached() {
        const threshold = Number(Plasmoid.configuration.redThresholdCents) / 100
        if (!Number.isFinite(threshold) || threshold < 0) return false

        return Object.keys(current).some(function(currency) {
            return currency.toUpperCase() === "USD"
                && current[currency] <= threshold
        })
    }

    function refresh() {
        const key = Plasmoid.configuration.apiKey.trim()
        if (busy) return
            if (!key) {
                current = ({})
                balance = "no Conn,"
                spent = "–"
                status = "no Conn,"
                return
            }

            busy = true
            const xhr = new XMLHttpRequest()
            xhr.timeout = 15000
            xhr.open("GET", "https://api.deepseek.com/user/balance")
            xhr.setRequestHeader("Authorization", "Bearer " + key)

            const handleRequestFailure = function(message) {
                busy = false
                if (key !== Plasmoid.configuration.apiKey.trim()) {
                    refresh()
                    return
                }
                current = ({})
                balance = "no Conn,"
                status = "no Conn, (" + message + ")"
            }

            xhr.ontimeout = function() {
                handleRequestFailure("Request timed out")
            }

            xhr.onerror = function() {
                handleRequestFailure("Network error")
            }

            xhr.onreadystatechange = function() {
                if (xhr.readyState !== XMLHttpRequest.DONE) return
                    busy = false

                    if (key !== Plasmoid.configuration.apiKey.trim()) {
                        refresh()
                        return
                    }

                    if (xhr.status !== 200) {
                        current = ({})
                        balance = "no Conn,"
                        status = "no Conn, (API error: " + xhr.status + ")"
                        return
                    }

                    try {
                        const data = JSON.parse(xhr.responseText)
                        const rows = data.balance_infos

                        if (!Array.isArray(rows) || !rows.length)
                            throw Error("No balance data available")

                            let base = JSON.parse(Plasmoid.configuration.baseline || "{}")
                            let b = [], s = [], now = {}

                            for (const row of rows) {
                                const c = row.currency, v = Number(row.total_balance)

                                if (!c || !Number.isFinite(v))
                                    throw Error("Invalid balance")

                                    now[c] = v

                                    if (!Number.isFinite(base[c])) base[c] = v

                                        b.push(v.toFixed(4) + " " + c)
                                        s.push((base[c] - v).toFixed(4) + " " + c)
                            }

                            current = now
                            Plasmoid.configuration.baseline = JSON.stringify(base)
                            balance = b.join(" / ")
                            spent = s.join(" / ")

                            status = (data.is_available ? "API available" : "API unavailable")
                            + " · " + Qt.formatTime(new Date(), "hh:mm:ss")

                    } catch(e) {
                        status = "Invalid response: " + e.message
                    }
            }

            xhr.send()
    }

    Timer {
        interval: Math.max(1, Number(Plasmoid.configuration.refreshIntervalMinutes) || 15) * 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Plasmoid.configuration

        function onApiKeyChanged() {
            Plasmoid.configuration.baseline = ""
            root.current = ({})
            root.balance = "no Conn,"
            root.spent = "–"
            root.status = "no Conn,"
            root.refresh()
        }
    }

    preferredRepresentation: compactRepresentation

    compactRepresentation: Item {
        id: compact

        readonly property int horizontalPadding: 6
        readonly property int verticalPadding: 2

        Layout.minimumWidth: amount.implicitWidth + 2 * horizontalPadding
        Layout.preferredWidth: amount.implicitWidth + 2 * horizontalPadding
        Layout.minimumHeight: amount.implicitHeight + 2 * verticalPadding
        implicitWidth: amount.implicitWidth + 2 * horizontalPadding
        implicitHeight: amount.implicitHeight + 2 * verticalPadding

        Rectangle {
            anchors.fill: parent
            radius: 3
            color: root.taskbarBackgroundColor
        }

        PC.Label {
            id: amount
            anchors.centerIn: parent
            color: root.taskbarTextColor
            text: root.balance.replace(
                /([0-9]+\.[0-9]+) USD/g,
                                       function(match, value) {
                                           return "$" + Number(value).toFixed(2)
                                       }
            )
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: 260
        Layout.minimumHeight: 220

        PC.Label {
            text: "Available balance"
        }

        PC.Label {
            text: root.balance
            font.pixelSize: 25
            font.bold: true
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        PC.Label {
            text: "Net balance decrease: " + root.spent
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        PC.Label {
            text: "Tokens: not available via the account API"
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        PC.Label {
            text: root.status
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        PC.Label {
            visible: Plasmoid.configuration.showThemeDiagnostics
            text: "v2.3 · theme " + (root.darkTheme ? "dark" : "light")
                  + " · text " + root.systemTextColor
                  + " · mode " + Plasmoid.configuration.amountColorMode
                  + " · limit " + (root.limitReached ? "reached" : "ok")
                  + " · fg " + root.taskbarTextColor
                  + " · bg " + root.taskbarBackgroundColor
            font.pixelSize: 10
            opacity: 0.7
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        RowLayout {
            PC.Button {
                text: "Refresh"
                enabled: !root.busy
                onClicked: root.refresh()
            }

            PC.Button {
                text: "Reset baseline"
                enabled: !root.busy && Object.keys(root.current).length > 0
                onClicked: {
                    Plasmoid.configuration.baseline = JSON.stringify(root.current)
                    root.refresh()
                }
            }
        }

        PC.Button {
            text: "View usage in dashboard"
            onClicked: Qt.openUrlExternally("https://platform.deepseek.com/usage")
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
