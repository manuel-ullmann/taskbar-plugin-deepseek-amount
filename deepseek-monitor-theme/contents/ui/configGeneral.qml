import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
Item {
    property alias cfg_apiKey: key.text
    property alias cfg_refreshIntervalMinutes: refreshInterval.value
    property alias cfg_redThresholdCents: redThreshold.value
    property alias cfg_useCustomColor: useCustomColor.checked
    property alias cfg_customColor: customColor.text
    property alias cfg_showThemeDiagnostics: showThemeDiagnostics.checked
    ColumnLayout {
        anchors.fill: parent
        QQC.Label { text: "DeepSeek API-Token" }
        QQC.TextField { id: key; echoMode: TextInput.Password; Layout.fillWidth: true }
        QQC.Label { text: "Refresh interval (minutes)" }
        QQC.SpinBox { id: refreshInterval; from: 1; to: 1440; value: 15; editable: true; Layout.fillWidth: true }
        QQC.Label { text: "Taskbar amount color" }
        QQC.Label { text: "Automatic: the amount uses the text color of the panel's Plasma color group, so it always contrasts with the panel and follows every light/dark switch by itself."; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        QQC.CheckBox { id: useCustomColor; text: "Use a custom text color instead" }
        RowLayout {
            Rectangle { width: 24; height: 24; color: customColor.text; border.color: "#808080" }
            QQC.TextField { id: customColor; text: "#FFFFFF"; placeholderText: "#FFFFFF"; enabled: useCustomColor.checked; Layout.fillWidth: true }
        }
        QQC.Label { text: "Red background at or below (USD)" }
        QQC.SpinBox {
            id: redThreshold
            from: 0
            to: 1000000
            value: 100
            stepSize: 10
            editable: true
            textFromValue: function(value, locale) { return "$" + (value / 100).toFixed(2) }
            valueFromText: function(text, locale) {
                const amount = Number(text.replace(/[^0-9.-]/g, ""))
                return Number.isFinite(amount) ? Math.round(amount * 100) : 0
            }
            Layout.fillWidth: true
        }
        QQC.Label { text: "The API-Token is stored locally in the Plasma configuration without encryption."; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        QQC.CheckBox {
            id: showThemeDiagnostics
            text: "Show theme diagnostics in the popup"
            Layout.fillWidth: true
        }
        Item { Layout.fillHeight: true }
    }
}
