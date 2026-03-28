import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: card
    height: 100
    color: highlighted ? "#6c757d" : "#3c3c3c"
    border.color: "#555555"
    border.width: 1
    radius: 8
    
    property string title: ""
    property string description: ""
    property string icon: "📊"  // Emoji support!
    property bool highlighted: false
    
    signal clicked()
    
    // Hover effect
    states: State {
        name: "hovered"
        when: mouseArea.containsMouse
        PropertyChanges { 
            target: card
            color: highlighted ? "#5a6268" : "#4a4a4a"
        }
    }
    
    transitions: Transition {
        ColorAnimation { duration: 150 }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: card.clicked()
    }
    
    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15
        
        // Icon (emoji)
        Text {
            text: icon
            font.pixelSize: 32
            font.family: "Segoe UI Emoji"  // Better emoji rendering
        }
        
        // Text content
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5
            
            Text {
                text: title
                font.pixelSize: 17
                font.weight: Font.Bold
                color: highlighted ? "#ffffff" : "#e0e0e0"
            }
            
            Text {
                text: description
                font.pixelSize: 14
                color: highlighted ? "#ffffff" : "#999999"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }
}
