import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasma5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        function launch(command) { connectSource(command) }
        onNewData: disconnectSource(sourceName)
    }
    compactRepresentation: Item {
        implicitWidth: 52
        implicitHeight: 44
        Rectangle {
            anchors.fill: parent
            radius: 14
            color: "#203b62"
            border.width: 1
            border.color: "#559cff"
        }
        Text {
            anchors.centerIn: parent
            text: "C"
            color: "#ffffff"
            font.pixelSize: 24
            font.bold: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: runner.launch("chromiumlinux-launcher")
            Accessible.name: "Abrir ChromiumLinux"
        }
    }
    fullRepresentation: Item {
        implicitWidth: 350
        implicitHeight: 58
        Rectangle {
            anchors.fill: parent
            radius: 18
            color: "#17243a"
            border.width: 1
            border.color: "#38577f"
        }
        RowLayout {
            anchors.fill: parent
            anchors.margins: 7
            spacing: 4
            Repeater {
                model: [
                    {label: "Chromium", icon: "chromium", command: "chromium"},
                    {label: "Archivos", icon: "system-file-manager", command: "dolphin"},
                    {label: "Terminal", icon: "utilities-terminal", command: "konsole"},
                    {label: "Tienda", icon: "plasma-discover", command: "plasma-discover"},
                    {label: "Ajustes", icon: "settings-configure", command: "systemsettings"}
                ]
                delegate: ToolButton {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: modelData.label
                    icon.name: modelData.icon
                    display: AbstractButton.IconOnly
                    ToolTip.visible: hovered
                    ToolTip.text: modelData.label
                    Accessible.name: modelData.label
                    onClicked: runner.launch(modelData.command)
                    background: Rectangle {
                        radius: 12
                        color: parent.down ? "#315f9d" : parent.hovered ? "#29466d" : "transparent"
                    }
                }
            }
        }
    }
}
