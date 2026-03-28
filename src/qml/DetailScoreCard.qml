import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    height: 110
    color: "#2b2b2b"
    radius: 8
    border.color: "#555555"
    border.width: 1
    
    property string title: ""
    property real score: 0
    property string scoreColor: "#ffc107"
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 8
        
        Item { Layout.fillHeight: true; Layout.preferredHeight: 3 }
        
        Text {
            text: title
            font.pixelSize: 13
            font.weight: Font.Bold
            color: "#e0e0e0"
        }
        
        Text {
            text: score.toFixed(1) + "/100"
            font.pixelSize: 24
            font.weight: Font.Bold
            color: scoreColor
        }
        
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            color: "#3c3c3c"
            radius: 4
            
            Rectangle {
                width: (score / 100) * parent.width
                height: parent.height
                color: scoreColor
                radius: 4
            }
        }
        
        Item { Layout.fillHeight: true; Layout.preferredHeight: 3 }
    }
}
