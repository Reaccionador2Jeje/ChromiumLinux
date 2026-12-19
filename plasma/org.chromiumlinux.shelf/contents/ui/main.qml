import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    compactRepresentation: Item {
        implicitWidth: 54
        implicitHeight: 42
        Rectangle {
            anchors.fill: parent
            radius: 13
            color: "#26364d"
            border.color: "#4c91ff"
            Text { anchors.centerIn: parent; text: "C"; color: "white"; font.pixelSize: 23; font.bold: true }
        }
    }
    fullRepresentation: Item {
        implicitWidth: 390
        implicitHeight: 58
        Rectangle {
            anchors.fill: parent
            radius: 17
            color: "#18212f"
            border.color: "#34445d"
        }
        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 7
            Repeater {
                model: [
                    {label: "Inicio", icon: "start-here-kde", command: "chromiumlinux-launcher"},
                    {label: "Chromium", icon: "chromium", command: "chromium"},
                    {label: "Archivos", icon: "system-file-manager", command: "dolphin"},
                    {label: "Terminal", icon: "utilities-terminal", command: "konsole"}
                ]
                delegate: ToolButton {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: modelData.label
                    icon.name: modelData.icon
                    display: AbstractButton.TextUnderIcon
                    onClicked: {
                        if (modelData.command === "chromiumlinux-launcher")
                            Qt.openUrlExternally("applications:");
                        else
                            plasmoid.nativeInterface // keep the applet independent of shell internals
                    }
                }
            }
        }
    }
}
