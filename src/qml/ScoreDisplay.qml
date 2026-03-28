import QtQuick 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    spacing: 3
    
    property string label: "Score"
    property real score: 0
    property color scoreColor: "#ffffff"
    
    Text {
        text: label
        font.pixelSize: 10
        color: "#999999"
    }
    
    Text {
        text: score.toFixed(1)
        font.pixelSize: 16
        font.weight: Font.Bold
        color: scoreColor
    }
}
