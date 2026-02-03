import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

WrapperItem {
    id: root

    width: 350
    height: 75

    margin: 10

    FatProgress {
        id: progress

        size: parent.width

        highlightThickness: parent.height - root.margin * 2
        troughThickness: 15

        progress: Pipewire.defaultAudioSink?.audio?.volume || 0
        icon: iconContainer

        cursorShape: Qt.PointingHandCursor

        property real lastVal: 0

        onValueChanged: value => {
            const newVal = parseInt(value * 30) / 30;

            if (Math.abs(lastVal - newVal) >= 0.0001) {
                lastVal = newVal;

                if (!progress.interacting)
                    progress.progress = newVal

                Pipewire.defaultAudioSink.audio.volume = newVal;
            }

        }

        Connections {
            target: Pipewire.defaultAudioSink

            function onReadyChanged() {
                objectTracker.objects.push(Pipewire.defaultAudioSink.audio);
                defaultSinkConnection.target = Pipewire.defaultAudioSink.audio;
                defaultSinkConnection.enabled = true;
            }
        }

        Connections {
            id: defaultSinkConnection
            enabled: false
            ignoreUnknownSignals: true

            function onVolumeChanged() {
                if (!progress.interacting)
                    progress.progress = Pipewire.defaultAudioSink.audio.volume;
            }
        }

        PwObjectTracker {
            id: objectTracker
            objects: [Pipewire.defaultAudioSink]
        }

        Item {
            id: iconContainer

            width: parent.height
            height: width

            Text {
                id: icon

                color: Pipewire.defaultAudioSink?.audio?.muted? "orange":"white"
               	text: "&#xef8e;"
                textFormat: Text.MarkdownText
                font.family: "tabler-icons"
                font.pixelSize: parent.width* 2 / 3

                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: {
                    Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted
                }
            }
        }
    }
}
