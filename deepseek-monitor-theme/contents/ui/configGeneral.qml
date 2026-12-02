import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
Item {
    property alias cfg_apiKey: key.text
    property alias cfg_refreshIntervalMinutes: refreshInterval.value
    property alias cfg_amountColorMode: amountColorMode.currentIndex
    property alias cfg_redThresholdCents: redThreshold.value
    property alias cfg_lightAmountColor: lightAmountColor.text
    property alias cfg_darkAmountColor: darkAmountColor.text
    property alias cfg_showThemeDiagnostics: showThemeDiagnostics.checked
    ColumnLayout {
        anchors.fill: parent
        QQC.Label { text: "DeepSeek API-Token" }
        QQC.TextField { id: key; echoMode: TextInput.Password; Layout.fillWidth: true }
        QQC.Label { text: "Refresh interval (minutes)" }
        QQC.SpinBox { id: refreshInterval; from: 1; to: 1440; value: 15; editable: true; Layout.fillWidth: true }
        QQC.Label { text: "Taskbar amount color" }
        QQC.ComboBox { id: amountColorMode; model: ["System (automatic)", "Light", "Dark"]; Layout.fillWidth: true }
        QQC.Label { text: "System follows the light/dark switch of the Plasma theme automatically (Plasma style colors). If the panel is dark but the text stays dark, select \"Dark\"."; wrapMode: Text.WordWrap; Layout.fillWidth: true }
        QQC.Label { text: "Light mode text color" }
        RowLayout {
            Rectangle { width: 24; height: 24; color: lightAmountColor.text; border.color: "#808080" }
            QQC.TextField { id: lightAmountColor; text: "#000000"; placeholderText: "#000000"; Layout.fillWidth: true }
        }
        QQC.Label { text: "Dark mode text color" }
        RowLayout {
            Rectangle { width: 24; height: 24; color: darkAmountColor.text; border.color: "#808080" }
            QQC.TextField { id: darkAmountColor; text: "#FFFFFF"; placeholderText: "#FFFFFF"; Layout.fillWidth: true }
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
