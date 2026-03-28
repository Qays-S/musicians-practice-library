import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: welcomeScreen
    color: "#2b2b2b"
    
    signal proceed()
    signal exit()
    
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 30
        width: 500
        
        // Logo/Title
        Text {
            text: "Musicians Library"
            font.pixelSize: 36
            font.weight: Font.Bold
            color: "#ffc107"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Text {
            text: "Practice Analysis & Progress Tracking"
            font.pixelSize: 16
            color: "#999999"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { height: 20 }
        
        // Welcome message
        Rectangle {
            Layout.fillWidth: true
            height: 150
            color: "#3c3c3c"
            border.color: "#555555"
            border.width: 1
            radius: 8
            
            Text {
                anchors.centerIn: parent
                width: parent.width - 60
                text: "Welcome to Musicians Library!\n\nAnalyze your practice sessions, track your progress, and improve your musical skills with real-time feedback on pitch accuracy and timing."
                font.pixelSize: 14
                color: "#e0e0e0"
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 1.4
            }
        }
        
        Item { height: 20 }
        
        // Buttons
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 20
            
            Button {
                text: "Proceed"
                font.pixelSize: 14
                font.weight: Font.Bold
                Layout.preferredWidth: 150
                Layout.preferredHeight: 45
                
                background: Rectangle {
                    color: parent.hovered ? "#5a6268" : "#6c757d"
                    radius: 6
                    
                    Behavior on color {
                        ColorAnimation { duration: 150 }
                    }
                }
                
                contentItem: Text {
                    text: parent.text
                    font: parent.font
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: proceed()
            }
            
            Button {
                text: "Exit"
                font.pixelSize: 14
                Layout.preferredWidth: 150
                Layout.preferredHeight: 45
                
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
                    font: parent.font
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: exit()
            }
        }
    }
}
