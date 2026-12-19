import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: root
    width: 1280
    height: 720
    color: "#101820"

    property string lastUser: (sddm.lastUser || "")
    property int selectedSession: 0

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#142b3b" }
            GradientStop { position: 0.55; color: "#101820" }
            GradientStop { position: 1.0; color: "#080d12" }
        }
    }

    Rectangle {
        width: 520
        height: 440
        radius: 28
        color: "#e8202b35"
        border.color: "#354b5b"
        border.width: 1
        anchors.centerIn: parent

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 42
            spacing: 18

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 76
                height: 76
                radius: 22
                color: "#ffffff"
                Text {
                    anchors.centerIn: parent
                    text: "C"
                    color: "#1684d6"
                    font.pixelSize: 48
                    font.bold: true
                }
            }

            Label {
                Layout.fillWidth: true
                text: "ChromiumLinux"
                color: "#ffffff"
                font.pixelSize: 30
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }
            Label {
                Layout.fillWidth: true
                text: "Inicia sesión para continuar"
                color: "#b8c8d4"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
            }

            TextField {
                id: userField
                Layout.fillWidth: true
                placeholderText: "Usuario"
                text: root.lastUser
                selectByMouse: true
                enabled: !sddm.isPassword
                onAccepted: passwordField.forceActiveFocus()
            }

            TextField {
                id: passwordField
                Layout.fillWidth: true
                placeholderText: "Contraseña"
                echoMode: TextInput.Password
                onAccepted: loginButton.clicked()
            }

            ComboBox {
                id: sessionBox
                Layout.fillWidth: true
                model: sddm.sessions
                textRole: "name"
                currentIndex: Math.max(0, sddm.defaultSession ? 0 : root.selectedSession)
                visible: count > 1
            }

            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                text: "Iniciar sesión"
                onClicked: {
                    if (userField.text.length > 0)
                        sddm.login(userField.text, passwordField.text, sessionBox.currentIndex)
                }
            }

            Label {
                id: message
                Layout.fillWidth: true
                text: ""
                color: "#ff8c8c"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            message.text = "No se pudo iniciar sesión. Comprueba tus datos."
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            message.text = ""
        }
    }

    Component.onCompleted: {
        if (userField.text.length === 0)
            userField.forceActiveFocus()
        else
            passwordField.forceActiveFocus()
    }
}
