import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    height: 70
    color: "#2b2b2b"
    border.color: "#555555"
    border.width: 1
    radius: 6
    
    property string label: ""
    property string fileName: ""
    
    signal selectFile()
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8
        
        Text {
            text: label
            font.pixelSize: 12
            color: "#999999"
        }
        
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            
            Text {
                text: fileName || "No file selected"
                font.pixelSize: 13
                color: fileName ? "#e0e0e0" : "#666666"
                elide: Text.ElideMiddle
                Layout.fillWidth: true
            }
            
            Button {
                text: "Browse..."
                Layout.preferredWidth: 100
                
                background: Rectangle {
                    color: parent.hovered ? "#5a6268" : "#6c757d"
                    radius: 4
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: selectFile()
            }
        }
    }
}
