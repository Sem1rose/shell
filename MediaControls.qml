import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.widgets.progress

WrapperItem {
    id: root

    required property MprisPlayer modelData
    property string artworkUrl
    property string artworkPath

    margin: 15
    implicitHeight: columnLay.implicitHeight + margin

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
            artworkPath = artworkUrl.replace("file://", "");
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
            artwork.source = "../data/icons/image-off.svg";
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
                artwork.source = "../data/icons/image-off.svg";
                console.error("error downloading", root.artworkUrl, root.artworkPath);
            }
        }

        command: ["curl", "-s", root.artworkUrl, "-o", root.artworkPath]
    }

    ColumnLayout {
        id: columnLay
        spacing: 10

        RowLayout {
            spacing: 10
            Layout.preferredWidth: root.implicitWidth

            RoundedImage {
                id: artwork

                onImageLoaded: {
                    if (status !== Image.Ready)
                        root.downloadArtwork();
                }

                source: "../data/icons/image-off.svg"
                implicitHeight: 125
                implicitWidth: 125

                radius: 20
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
                radius: root.modelData.isPlaying ? (children[0].containsMouse ? 23 : 20) : (children[0].containsMouse ? implicitHeight / 2 - 3 : implicitHeight / 2)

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

                SvgIcon {
                    iconName: root.modelData.isPlaying ? "pause-rounded" : "play-arrow-rounded"
                    fillColor: root.modelData.isPlaying ? Config.colors.on_primary : (playPauseMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary)
                    strokeWidth: 0

                    width: parent.width / 1.5
                    height: parent.width / 1.5
                    anchors.centerIn: parent
                }
            }
        }

        RowLayout {
            Layout.preferredWidth: root.implicitWidth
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

                SvgIcon {
                    iconName: "skip-previous-rounded"
                    fillColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant
                    strokeWidth: 0

                    width: parent.width
                    height: parent.width
                    anchors.centerIn: parent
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

                SvgIcon {
                    iconName: root.modelData.shuffle ? "arrows-shuffle" : "arrows-right"
                    fillColor: "transparent"
                    strokeColor: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest
                    strokeWidth: 2

                    anchors.centerIn: parent
                    width: parent.width / 1.25
                    height: parent.width / 1.25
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
                wavesAmplitude: root.modelData.isPlaying? 2 : 0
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

                SvgIcon {
                    iconName: root.modelData.loopState === MprisLoopState.Track ? "repeat-one-rounded" : "repeat-rounded"
                    fillColor: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest
                    strokeWidth: 0

                    anchors.centerIn: parent
                    width: parent.width / 1.25
                    height: parent.width / 1.25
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

                SvgIcon {
                    iconName: "skip-next-rounded"
                    fillColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant
                    strokeWidth: 0

                    width: parent.width
                    height: parent.width
                    anchors.centerIn: parent
                }
            }
        }
    }
}
