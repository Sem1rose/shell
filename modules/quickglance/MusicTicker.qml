import Quickshell
import Quickshell.Services.Mpris

import QtQuick

import qs.widgets
import qs.services

Item {
    id: root

    implicitHeight: 55
    implicitWidth: Math.max(Math.min(300, implicitHeight + text.implicitWidth + 20), 200)

    property real padding: 7
    required property bool selected

    function update(data: MprisPlayer, show: bool) {
        if (!(data.trackArtist && data.trackTitle)) {
            return
        }
        text.text = (data.trackArtist || "Unknown") + " - " + (data.trackTitle || "Unknown")

        const artworkUrl = data.trackArtUrl;
        var artworkPath;
        if (artworkUrl === "" || artworkUrl.startsWith("file://") || artworkUrl.startsWith("data:image/")) {
            artworkPath = artworkUrl
        } else
            artworkPath = "/home/semirose/.cache/artworks/" + artworkUrl.split("/")[artworkUrl.split("/").length - 1];

        artwork.source = artworkPath;

        if (show)
            triggerShow();
    }
    function triggerShow() {
        show();
        hideTimer.restart();
    }

    signal show();
    signal hide();

    Behavior on implicitWidth {
        enabled: root.selected

        NumberAnimation {
           	duration: 300
           	easing.type: Easing.OutBack
            easing.overshoot: 1.5
        }
    }

    Timer {
        id: hideTimer

        interval: 4000

        onTriggered: {
            root.hide();
        }
    }

    Variants {
        model: {
            return Mpris.players.values.filter(player => player.identity.toLowerCase().includes("spotify") || player.identity.toLowerCase().includes("astra"));
        }

        Connections {
            required property var modelData
            target: modelData

            // function onTrackTitleChanged() {
            //     root.update(modelData, true)
            // }
            // function onTrackArtistChanged() {
            //     root.update(modelData, true)
            // }
            function onTrackArtUrlChanged() {
                root.update(modelData, true)
            }
            function onIsPlayingChanged() {
                if (modelData.isPlaying)
                    root.triggerShow();
            }

            Component.onCompleted: {
                root.update(modelData, false)
            }
        }
    }

    RoundedImage {
        id: artwork

        effects: true
        radius: implicitHeight / 2
        sourceWidth: implicitWidth
        implicitWidth: parent.implicitHeight - 2 * root.padding
        implicitHeight: parent.implicitHeight - 2 * root.padding

        anchors.left: parent.left
        anchors.leftMargin: root.padding
        anchors.top: parent.top
        anchors.topMargin: root.padding

        NumberAnimation {
           	target: artwork
           	property: "rotation"
           	running: true
            onFinished: {
                running = true
            }

           	from: 0
           	to: 360
           	duration: 10000
        }
    }

    Text {
        id: text

        width: 300 - artwork.implicitWidth - 10 - 20
        anchors.left: artwork.right
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        font.weight: 600
        font.family: "lexend"
        font.pixelSize: 14
        elide: Qt.ElideRight

        color: Config.colors.on_primary_container
    }
}
