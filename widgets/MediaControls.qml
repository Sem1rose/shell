import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import qs.widgets.progress

RoundedImage {
    id: root

    required property MprisPlayer modelData
    required property var maxWidth
    property real margins: 15
    property string artworkUrl
    property string artworkPath
    property real bottomPadding: 0

    effects: true
    blur: 70
    contrast: 0.3
    vertical: true
    brightness: -0.1
    colorization: 0.4
    sourceWidth: maxWidth
    source: artwork.source
    colorizationColor: Config.colors.on_primary
    implicitHeight: columnLay.implicitHeight + 2 * margins + bottomPadding

    function loadArtwork() {
        artworkUrl = modelData.trackArtUrl;
        if (artworkUrl === "" || artworkUrl.startsWith("file://") || artworkUrl.startsWith("data:image/")) {
            artworkPath = artworkUrl
            artworkUrl = "";
        } else
            artworkPath = "/home/semirose/.cache/artworks/" + artworkUrl.split("/")[artworkUrl.split("/").length - 1];

        artwork.source = artworkPath;
    }

    function downloadArtwork() {
        if (artworkUrl !== "") {
            console.log("downloading ", artworkUrl);

            artworkDownloader.running = true;
        } else
            artwork.source = "";
    }

    Component.onCompleted: loadArtwork()

    Connections {
        target: root.modelData

        function onTrackArtUrlChanged() {
            root.loadArtwork();
        }
    }

    Process {
        id: artworkDownloader
        workingDirectory: ".cache/artworks"

        command: ["curl", "-s", root.artworkUrl, "-o", root.artworkPath]

        onExited: status => {
            if (status === 0) {
                console.log("downloaded", root.artworkUrl, "successfully!", root.artworkPath);

                artwork.source = "";
                artwork.source = root.artworkPath;
            } else {
                console.error("error downloading", root.artworkUrl, root.artworkPath);

                artwork.source = "";
            }
        }
    }

    ColumnLayout {
        id: columnLay

        spacing: 10
        x: root.margins
        y: root.margins
        implicitWidth: root.implicitWidth - root.margins * 2

        RowLayout {
            spacing: 10
            Layout.fillWidth: true

            Icon {
                scale: 0.5
                radius: 20
                icon: "music"
                implicitWidth: 125
                implicitHeight: 125
                backgroundColor: Config.colors.surface_bright
                foregroundColor: artwork.source === "" ? Config.colors.tertiary : "transparent"

                RoundedImage {
                    id: artwork

                    sourceHeight: height
                    anchors.fill: parent
                    radius: parent.radius

                    onImageLoaded: {
                        if (status !== Image.Ready)
                            root.downloadArtwork();
                    }
                }
            }

            Item {
                Layout.fillWidth: true

                Column {
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        font.weight: 800
                        font.pixelSize: 18
                        elide: Qt.ElideRight
                        font.family: "lexend"
                        width: parent.parent.width
                        color: Config.colors.primary
                        text: root.modelData.trackTitle
                    }
                    Text {
                        width: parent.parent.width

                        text: (root.modelData.trackArtist || "Unknown") + " - " + (root.modelData.trackAlbum || "Unknown")
                        color: Config.colors.tertiary
                        font.family: "lexend"
                        font.pixelSize: 10

                        elide: Qt.ElideRight
                    }
                }
            }

            // ColumnLayout {
            //     Layout.alignment: Qt.AlignCenter
            //     spacing: 10

            //     Rectangle {
            //         color: "green"
            //         implicitHeight: 23
            //         implicitWidth: 23

            //         radius: 3
            //         topRightRadius: 20
            //         Layout.alignment: Qt.AlignRight | Qt.AlignTop

            //         MouseArea {
            //             anchors.fill: parent

            //             hoverEnabled: root.modelData.canQuit
            //             cursorShape: root.modelData.canQuit ? Qt.PointingHandCursor : Qt.ArrowCursor

            //             onPressed: {
            //                 if (root.modelData.canQuit)
            //                     root.modelData.quit();
            //             }
            //         }
            //     }
            // }

            Icon {
                enabled: root.modelData.canTogglePlaying

                scale: 0.6
                implicitWidth: 65
                implicitHeight: 65
                icon: root.modelData.isPlaying ? "pause" : "play"
                backgroundColor: root.modelData.isPlaying ? Config.colors.primary : Config.colors.primary_container
                radius: root.modelData.isPlaying ? (playPauseMouseArea.containsMouse ? 23 : 20) : (playPauseMouseArea.containsMouse ? implicitHeight / 2 - 3 : implicitHeight / 2)
                foregroundColor: root.modelData.isPlaying ? Config.colors.on_primary : (playPauseMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary)

                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on foregroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on backgroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: playPauseMouseArea

                    anchors.fill: parent
                    hoverEnabled: root.modelData.canTogglePlaying
                    cursorShape: root.modelData.canTogglePlaying ? Qt.PointingHandCursor : Qt.ForbiddenCursor

                    onPressed: {
                        if (root.modelData.canTogglePlaying)
                            root.modelData.togglePlaying();
                    }
                }
            }
        }

        RowLayout {
            Layout.preferredWidth: parent.implicitWidth
            Layout.bottomMargin: -10
            Layout.topMargin: -5

            function secsToDuration(seconds) {
              const hours = Math.floor(seconds / 3600);
              const mins = Math.floor(seconds / 60 - hours * 60);
              const secs = Math.floor(seconds - mins * 60 - hours * 3600);

              return [hours, mins, secs];
            }

            Text {
                text: {
                    const length = root.modelData.length
                    const prog = progressBar._prog * length

                    if (!root.modelData.lengthSupported && root.modelData.length === 0)
                        return ""

                    const [lengthHours, lengthMins, lengthSecs] = parent.secsToDuration(length);
                    const [hours, mins, secs] = parent.secsToDuration(prog);

                    const padZeros = x => {
                        return x < 10? "0" + x : x
                    }

                    if (lengthHours > 0)
                        return hours + ":" + padZeros(mins) + ":" + padZeros(secs)
                    else if (lengthMins > 0)
                        return padZeros(mins) + ":" + padZeros(secs)
                    else
                        return padZeros(secs)
                }

                font.weight: 300
                font.family: "Lexend"
                font.pixelSize: 10
                color: Config.colors.secondary

                Layout.alignment: Qt.AlignLeft
            }
            Text {
                text: {
                    const length = root.modelData.length

                    if (!root.modelData.lengthSupported && root.modelData.length === 0)
                        return ""

                    const lengthHours = Math.floor(length / 3600)
                    const lengthMins = Math.floor(length / 60 - lengthHours * 60)
                    const lengthSecs = Math.floor(length - lengthMins * 60 - lengthHours * 3600)

                    const padZeros = x => {
                        return x < 10 ? "0" + x : x
                    }

                    if (lengthHours > 0)
                        return lengthHours + ":" + padZeros(lengthMins) + ":" + padZeros(lengthSecs)
                    else if (lengthMins > 0)
                        return padZeros(lengthMins) + ":" + padZeros(lengthSecs)
                    else
                        return padZeros(lengthSecs)
                }

                font.weight: 300
                font.family: "lexend"
                font.pixelSize: 10
                color: Config.colors.secondary

                Layout.alignment: Qt.AlignRight
            }
        }

        RowLayout {
            Layout.preferredWidth: parent.implicitWidth
            spacing: 10

            Icon {
                radius: 8
                implicitWidth: 25
                implicitHeight: 25
                icon: "previous"
                foregroundColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant
                backgroundColor: "transparent"

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.canGoPrevious
                    cursorShape: root.modelData.canGoPrevious ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onPressed: {
                        if (root.modelData.canGoPrevious)
                            root.modelData.previous();
                    }
                }
            }
            Icon {
                radius: 8
                scale: 0.8
                implicitWidth: 25
                implicitHeight: 25
                icon: root.modelData.shuffle ? "shuffle-on" : "shuffle-off"
                backgroundColor: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.primary : Config.colors.surface_container_lowest) : "transparent"
                foregroundColor: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_variant

                Behavior on foregroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on backgroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.shuffleSupported
                    cursorShape: root.modelData.shuffleSupported ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onPressed: {
                        if (root.modelData.shuffleSupported)
                            root.modelData.shuffle = !root.modelData.shuffle;
                    }
                }
            }
            WavyScale {
                id: progressBar

                visible: root.visible
                Layout.fillWidth: true

                size: 0
                progress: 0
                thickness: 6
                handleMargin: 4
                handleLength: 16
                handleThickness: 6

                liveChanges: false
                cursorShape: root.modelData.canSeek ? Qt.PointingHandCursor : Qt.ForbiddenCursor

                wavy: wavesAmplitude > 0
                wavesAmplitude: root.modelData.isPlaying ? 2 : 0
                wavesFrequency: 12

                Behavior on wavesAmplitude {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutQuad
                    }
                }

                Timer {
                    running: root.modelData.playbackState == MprisPlaybackState.Playing
                    interval: 500
                    repeat: true
                    onTriggered: {
                        if (!progressBar.interacting)
                            progressBar.progress = root.modelData.position / (root.modelData.lengthSupported ? root.modelData.length : 1);
                    }
                }

                onValueChanged: value => {
                    if (root.modelData.lengthSupported) {
                        root.modelData.position = value * root.modelData.length;
                    }
                }
            }
            Icon {
                radius: 8
                scale: 0.8
                implicitWidth: 25
                implicitHeight: 25
                icon: root.modelData.loopState === MprisLoopState.Track ? "repeat-one" : "repeat"
                backgroundColor: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.primary : Config.colors.surface_container_lowest) : "transparent"
                foregroundColor: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_variant

                Behavior on foregroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on backgroundColor {
                    ColorAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.loopSupported
                    cursorShape: root.modelData.loopSupported ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function nextLoopState() {
                        switch (root.modelData.loopState) {
                        case MprisLoopState.None:
                            root.modelData.loopState = MprisLoopState.Playlist;
                            break;
                        case MprisLoopState.Playlist:
                            root.modelData.loopState = MprisLoopState.Track;
                            break;
                        case MprisLoopState.Track:
                            root.modelData.loopState = MprisLoopState.None;
                            break;
                        }
                    }

                    onPressed: {
                        if (root.modelData.loopSupported)
                            nextLoopState();
                    }
                }
            }
            Icon {
                radius: 8
                icon: "next"
                implicitWidth: 25
                implicitHeight: 25
                foregroundColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.canGoNext
                    cursorShape: root.modelData.canGoNext ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onPressed: {
                        if (root.modelData.canGoNext)
                            root.modelData.next();
                    }
                }
            }
        }
    }
}
