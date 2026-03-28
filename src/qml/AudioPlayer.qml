import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtMultimedia

Rectangle {
    id: audioPlayer
    height: 90
    color: "#2b2b2b"
    radius: 8
    border.color: "#555555"
    border.width: 1
    
    property string label: ""
    property string audioPath: ""
    
    MediaPlayer {
        id: player
        source: audioPath ? "file:///" + audioPath : ""
        audioOutput: AudioOutput {}
        
        onPlaybackStateChanged: {
            console.log("Playback state:", playbackState)
        }
        
        onErrorOccurred: function(error, errorString) {
            console.log("Audio error:", errorString)
        }
    }
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10
        
        Item { Layout.fillHeight: true; Layout.preferredHeight: 5 }
        
        // Label and duration
        RowLayout {
            Layout.fillWidth: true
            
            Text {
                text: label
                font.pixelSize: 13
                font.weight: Font.Bold
                color: "#e0e0e0"
            }
            
            Item { Layout.fillWidth: true }
            
            Text {
                text: formatTime(player.position) + " / " + formatTime(player.duration)
                font.pixelSize: 11
                color: "#999999"
            }
        }
        
        // Progress bar
        Rectangle {
            Layout.fillWidth: true
            height: 4
            color: "#3c3c3c"
            radius: 2
            
            Rectangle {
                width: player.duration > 0 ? (player.position / player.duration) * parent.width : 0
                height: parent.height
                color: "#ffc107"
                radius: 2
            }
            
            MouseArea {
                anchors.fill: parent
                onClicked: function(mouse) {
                    if (player.duration > 0) {
                        player.position = (mouse.x / width) * player.duration
                    }
                }
            }
        }
        
        // Controls
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            
            Button {
                Layout.preferredWidth: 70
                Layout.preferredHeight: 30
                text: player.playbackState === MediaPlayer.PlayingState ? "Pause" : "Play"
                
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
                
                onClicked: {
                    if (player.playbackState === MediaPlayer.PlayingState) {
                        player.pause()
                    } else {
                        player.play()
                    }
                }
            }
            
            Button {
                Layout.preferredWidth: 70
                Layout.preferredHeight: 30
                text: "Stop"
                
                background: Rectangle {
                    color: parent.hovered ? "#4a4a4a" : "#3c3c3c"
                    border.color: "#555555"
                    border.width: 1
                    radius: 4
                }
                
                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "#e0e0e0"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                onClicked: {
                    player.stop()
                }
            }
            
            Item { Layout.fillWidth: true }
        }
        
        Item { Layout.fillHeight: true; Layout.preferredHeight: 5 }
    }
    
    function formatTime(ms) {
        var seconds = Math.floor(ms / 1000)
        var mins = Math.floor(seconds / 60)
        var secs = seconds % 60
        return mins + ":" + (secs < 10 ? "0" : "") + secs
    }
}
