import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: registerScreen
    color: "#2b2b2b"
    
    signal registerSuccess()
    signal backToLogin()
    
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 20
        width: 400
        
        Text {
            text: "Create Account"
            font.pixelSize: 28
            font.weight: Font.Bold
            color: "#e0e0e0"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Text {
            text: "Enter your information to get started"
            font.pixelSize: 13
            color: "#999999"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { height: 20 }
        
        // First Name
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            
            Text {
                text: "First Name"
                font.pixelSize: 12
                color: "#999999"
            }
            
            TextField {
                id: firstNameField
                Layout.fillWidth: true
                placeholderText: "Enter first name"
                
                background: Rectangle {
                    color: "#3c3c3c"
                    border.color: parent.activeFocus ? "#6c757d" : "#555555"
                    border.width: 1
                    radius: 6
                }
                
                color: "#e0e0e0"
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
            }
        }
        
        // Last Name
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            
            Text {
                text: "Last Name"
                font.pixelSize: 12
                color: "#999999"
            }
            
            TextField {
                id: lastNameField
                Layout.fillWidth: true
                placeholderText: "Enter last name"
                
                background: Rectangle {
                    color: "#3c3c3c"
                    border.color: parent.activeFocus ? "#6c757d" : "#555555"
                    border.width: 1
                    radius: 6
                }
                
                color: "#e0e0e0"
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
            }
        }
        
        // Username
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            
            Text {
                text: "Username"
                font.pixelSize: 12
                color: "#999999"
            }
            
            TextField {
                id: usernameField
                Layout.fillWidth: true
                placeholderText: "Choose a username"
                
                background: Rectangle {
                    color: "#3c3c3c"
                    border.color: parent.activeFocus ? "#6c757d" : "#555555"
                    border.width: 1
                    radius: 6
                }
                
                color: "#e0e0e0"
                font.pixelSize: 14
                leftPadding: 12
                rightPadding: 12
            }
        }
        
        // Error message
        Text {
            id: errorText
            text: ""
            font.pixelSize: 12
            color: "#dc3545"
            Layout.alignment: Qt.AlignHCenter
            visible: text !== ""
        }
        
        // Register button
        Button {
            Layout.fillWidth: true
            Layout.preferredHeight: 45
            text: "Create Account"
            enabled: firstNameField.text && lastNameField.text && usernameField.text
            
            background: Rectangle {
                color: parent.enabled ? (parent.hovered ? "#5a6268" : "#6c757d") : "#4a4a4a"
                radius: 6
                
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }
            
            contentItem: Text {
                text: parent.text
                font.pixelSize: 14
                font.weight: Font.Bold
                color: parent.enabled ? "#ffffff" : "#666666"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            
            onClicked: {
                console.log("Register button clicked")
                var success = userManager.registerUser(
                    firstNameField.text,
                    lastNameField.text,
                    usernameField.text
                )
                
                console.log("Registration result:", success)
                
                if (success) {
                    // Wait a moment for the signal to propagate
                    Qt.callLater(function() {
                        registerSuccess()
                    })
                } else {
                    errorText.text = "Username already exists"
                }
            }
        }
        
        Item { height: 10 }
        
        // Back to login
        Text {
            text: "<a href='#'>Back to Login</a>"
            font.pixelSize: 13
            color: "#ffc107"
            Layout.alignment: Qt.AlignHCenter
            
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: backToLogin()
            }
        }
    }
    
    // Listen for login success from userManager
    Connections {
        target: userManager
        function onLoginSuccess(username) {
            console.log("Login success received in RegisterScreen")
            // Emit our own signal
            registerSuccess()
        }
    }
}
