import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.widgets.progress

Item {
    id: root

    required property MprisPlayer modelData
    property string artworkUrl
    property string artworkPath
    property real margins: 15

    implicitHeight: columnLay.implicitHeight + margins

    Component.onCompleted: {
        loadArtwork();
    }

    Connections {
        target: root.modelData

        function onTrackArtUrlChanged() {
            root.loadArtwork();
        }
    }

    function loadArtwork() {
        artworkUrl = modelData.trackArtUrl;
        if (artworkUrl === "") {
            return;
        }

        if (artworkUrl.startsWith("file://")) {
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
        } else {
            artwork.source = "";
        }
    }

    Process {
        id: artworkDownloader
        workingDirectory: ".cache/artworks"

        onExited: status => {
            if (status === 0) {
                console.log("downloaded", root.artworkUrl, "successfully!", root.artworkPath);

                artwork.source = "";
                artwork.source = root.artworkPath;
            } else {
                artwork.source = "";
                console.error("error downloading", root.artworkUrl, root.artworkPath);
            }
        }

        command: ["curl", "-s", root.artworkUrl, "-o", root.artworkPath]
    }

    ColumnLayout {
        id: columnLay
        spacing: 10

        anchors.top: parent.top
        anchors.topMargin: root.margins
        anchors.left: parent.left
        anchors.leftMargin: root.margins

        implicitWidth: root.implicitWidth - root.margins * 2

        RowLayout {
            spacing: 10
            Layout.preferredWidth: parent.implicitWidth

            Icon {
                implicitHeight: 125
                implicitWidth: 125
                radius: 20
                icon: "music"
                scale: 0.5
                backgroundColor: artwork.source === "" ? Config.colors.surface_bright : "transparent"
                foregroundColor: artwork.source === "" ? Config.colors.tertiary : "transparent"

                RoundedImage {
                    id: artwork

                    stretch: true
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
                        width: parent.parent.width

                        text: root.modelData.trackTitle
                        color: Config.colors.primary
                        font.family: "lexend"
                        font.weight: 800
                        font.pixelSize: 18

                        elide: Qt.ElideRight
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

            // Rectangle {
            //     color: "green"
            //     implicitHeight: 23
            //     implicitWidth: 23

            //     radius: 3
            //     topRightRadius: 20
            //     Layout.alignment: Qt.AlignRight | Qt.AlignTop

            //     MouseArea {
            //         anchors.fill: parent

            //         hoverEnabled: root.modelData.canQuit
            //         cursorShape: root.modelData.canQuit ? Qt.PointingHandCursor : Qt.ArrowCursor

            //         onPressed: {
            //             if (root.modelData.canQuit)
            //                 root.modelData.quit();
            //         }
            //     }
            // }

            // }

            Rectangle {
                color: root.modelData.isPlaying ? Config.colors.primary : Config.colors.primary_container

                enabled: root.modelData.canTogglePlaying

                implicitHeight: 65
                implicitWidth: 65
                radius: root.modelData.isPlaying ? (playPauseMouseArea.containsMouse ? 23 : 20) : (playPauseMouseArea.containsMouse ? implicitHeight / 2 - 3 : implicitHeight / 2)

                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight

                Behavior on radius {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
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

                Icon {
                    icon: root.modelData.isPlaying ? "pause" : "play"
                    foregroundColor: root.modelData.isPlaying ? Config.colors.on_primary : (playPauseMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary)

                    anchors.centerIn: parent
                    implicitWidth: parent.width / 1.7
                    implicitHeight: parent.width / 1.7
                }
            }
        }

        RowLayout {
            Layout.preferredWidth: parent.implicitWidth
            spacing: 10

            Rectangle {
                color: "transparent"
                implicitHeight: 25
                implicitWidth: 25
                radius: 8

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.canGoPrevious
                    cursorShape: root.modelData.canGoPrevious ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onPressed: {
                        if (root.modelData.canGoPrevious)
                            root.modelData.previous();
                    }
                }

                Icon {
                    icon: "previous"
                    foregroundColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant

                    anchors.fill: parent
                }
            }

            Rectangle {
                implicitHeight: 25
                implicitWidth: 25
                radius: 8

                color: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.primary : Config.colors.surface_container) : Config.colors.surface_container_lowest

                Behavior on color {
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

                Icon {
                    icon: root.modelData.shuffle ? "shuffle-on" : "shuffle-off"
                    foregroundColor: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest

                    y: (parent.implicitHeight - implicitHeight) / 2
                    x: (parent.implicitWidth - implicitWidth) / 2
                    implicitWidth: parent.width / 1.2
                    implicitHeight: parent.width / 1.2
                }
            }
            WavyScale {
                id: progressBar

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

                        // console.log(root.modelData.position, root.modelData.length, root.modelData.lengthSupported, root.modelData.canSeek, root.modelData.positionSupported);
                    }
                }

                onValueChanged: value => {
                    if (root.modelData.lengthSupported) {
                        root.modelData.position = value * root.modelData.length;
                    }
                }
            }
            Rectangle {
                implicitHeight: 25
                implicitWidth: 25
                radius: 8

                color: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.primary : Config.colors.surface_container) : Config.colors.surface_container_lowest

                Behavior on color {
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

                Icon {
                    icon: root.modelData.loopState === MprisLoopState.Track ? "repeat-one" : "repeat"
                    foregroundColor: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest

                    y: (parent.implicitHeight - implicitHeight) / 2
                    x: (parent.implicitWidth - implicitWidth) / 2
                    implicitWidth: parent.width / 1.2
                    implicitHeight: parent.width / 1.2
                }
            }
            Rectangle {
                color: "transparent"
                implicitHeight: 25
                implicitWidth: 25
                radius: 8

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.canGoNext
                    cursorShape: root.modelData.canGoNext ? Qt.PointingHandCursor : Qt.ArrowCursor

                    onPressed: {
                        if (root.modelData.canGoNext)
                            root.modelData.next();
                    }
                }

                Icon {
                    icon: "next"
                    foregroundColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant

                    anchors.fill: parent
                }
            }
        }
    }
}
