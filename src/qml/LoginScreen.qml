import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: loginScreen
    color: "#2b2b2b"
    
    signal loginSuccess()
    signal registerRequested()
    
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 20
        width: 400
        
        Text {
            text: "Login"
            font.pixelSize: 28
            font.weight: Font.Bold
            color: "#e0e0e0"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Text {
            text: "Select your username or create a new account"
            font.pixelSize: 13
            color: "#999999"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { height: 20 }
        
        // Username selection
        Rectangle {
            Layout.fillWidth: true
            height: 50
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 6
            
            ComboBox {
                id: usernameCombo
                anchors.fill: parent
                anchors.margins: 2
                model: userManager.getAllUsernames()
                
                background: Rectangle {
                    color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.displayText
                    font.pixelSize: 14
                    color: "#e0e0e0"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                }
            }
        }
        
        // Login button
        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 45
            text: "Login"
            
            background: Rectangle {
                color: parent.hovered ? "#5a6268" : "#6c757d"
                radius: 6
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }
            
            contentItem: Text {
                text: parent.text
                font.pixelSize: 14
                font.weight: Font.Bold
                color: "#ffffff"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            onClicked: {
                if (usernameCombo.currentText) {
                    userManager.login(usernameCombo.currentText)
                }
            }
        }
        
        // Guest button
        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 45
            text: "Continue as Guest"
            
            background: Rectangle {
                color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                border.color: "#555555"
                border.width: 1
                radius: 6
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }
            
            contentItem: Text {
                text: parent.text
                font.pixelSize: 14
                color: "#e0e0e0"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            onClicked: {
                userManager.loginAsGuest()
            }
        }
        
        Item { height: 10 }
        
        // Register link
        Text {
            text: "<a href='#'>Create new account</a>"
            font.pixelSize: 13
            color: "#ffc107"
            Layout.alignment: Qt.AlignHCenter
            
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: registerRequested()
            }
        }
    }
}
