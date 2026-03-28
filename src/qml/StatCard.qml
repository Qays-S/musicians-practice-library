import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    height: 140
    color: "#3c3c3c"
    border.color: "#555555"
    border.width: 1
    radius: 8
    
    property string title: ""
    property string value: ""
    property string icon: ""
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 5
        
        Item { Layout.preferredHeight: 2 }
        
        // Icon
        Text {
            text: icon
            font.pixelSize: 32
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { Layout.preferredHeight: 3 }
        
        // Value
        Text {
            text: value
            font.pixelSize: 36
            font.weight: Font.Bold
            color: "#e0e0e0"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { Layout.preferredHeight: 8 }
        
        // Title (stays inside the box)
        Text {
            text: title
            font.pixelSize: 14
            color: "#999999"
            Layout.alignment: Qt.AlignHCenter
        }
        
        Item { Layout.preferredHeight: 10 }
    }
}
