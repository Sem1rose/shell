import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts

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
            artwork.source = "image-off.svg";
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
                artwork.source = "image-off.svg";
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

                source: "image-off.svg"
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

                //         Image {
                //             source: "image-off.svg"
                //             anchors.centerIn: parent
                //             width: parent.width / 1.5
                //             height: parent.width / 1.5
                // // sourceSize: Qt.size(width / 2, height / 2);

                //             layer.enabled: true
                //             layer.samplerName: "iSource"
                //             layer.smooth: true
                //             layer.effect: ShaderEffect {
                //                 property color targetColor: ass.containsMouse? "green": "orange"
                //                 Behavior on targetColor {
                //                     ColorAnimation {
                //                        	duration: 100
                //                     }
                //                 }

                //                 fragmentShader: "recolor.frag.qsb"
                //             }
                //         }
                Shape {
                    width: parent.width / 1.5
                    height: parent.height / 1.5

                    fillMode: Shape.PreserveAspectFit
                    anchors.centerIn: parent

                    preferredRendererType: Shape.CurveRenderer

                    smooth: true
                    antialiasing: true

                    ShapePath {
                        fillColor: root.modelData.isPlaying ? Config.colors.primary_container : (playPauseMouseArea.containsMouse ? Config.colors.secondary : Config.colors.primary)
                        Behavior on fillColor {
                            ColorAnimation {
                                duration: 100
                            }
                        }
                        strokeWidth: 0

                        PathSvg {
                            path: "m 23.26953,0 a 23.273047,23.272887 0 0 0 -16.4547708,6.8182299 23.273047,23.272887 0 0 0 0,32.9093151 L 30.178716,63.091343 c -4.45094,9.272306 -6.886804,19.48343 -6.909186,29.954753 a 23.275375,23.275215 0 0 0 0,0.04546 V 418.91197 c 0,38.28405 31.53483,69.81867 69.819142,69.81867 H 418.91134 c 10.61716,0 20.8479,-2.45515 30.04587,-6.86369 l 23.3185,23.31834 a 23.273047,23.272887 0 0 0 32.90954,0 23.273047,23.272887 0 0 0 0,-32.90931 L 467.91202,435.00299 307.36434,274.45644 235.45428,202.54685 169.58973,136.68276 76.81572,43.909394 39.724301,6.8182299 A 23.273047,23.272887 0 0 0 23.26953,0 Z m 162.91133,23.272887 a 23.273047,23.272887 0 0 0 -23.27304,23.272888 23.273047,23.272887 0 0 0 23.27304,23.272887 h 232.73048 c 13.12898,0 23.27305,10.143996 23.27305,23.272888 v 176.54669 l -30.09133,-30.09113 a 23.273047,23.272887 0 0 0 -32.90954,0 23.273047,23.272887 0 0 0 0,32.90931 l 69.81915,69.81866 a 23.273047,23.272887 0 0 0 6.7728,4.5455 23.273047,23.272887 0 0 0 1.27276,0.59089 23.273047,23.272887 0 0 0 7.72737,1.54549 23.273047,23.272887 0 0 0 0.68183,0.13635 23.273047,23.272887 0 0 0 0.68183,-0.13635 23.273047,23.272887 0 0 0 7.72738,-1.54549 23.273047,23.272887 0 0 0 1.27275,-0.59089 23.273047,23.272887 0 0 0 6.77281,-4.5455 23.273047,23.272887 0 0 0 6.81828,-16.45466 V 93.09155 c 0,-38.284049 -31.53484,-69.818663 -69.81914,-69.818663 z M 69.815625,102.72798 122.81636,155.72834 c -5.52274,10.90253 -7.97353,22.63387 -7.31829,33.77297 1.06309,18.07209 9.29229,34.0651 21.18211,45.95487 11.88982,11.88972 27.88295,20.11887 45.95518,21.18196 11.13917,0.65524 22.87058,-1.79555 33.77319,-7.31823 l 41.59149,41.59118 -151.27482,151.27377 H 93.088672 c -13.128982,0 -23.273047,-10.144 -23.273047,-23.27289 z M 290.90958,323.8204 409.27485,442.18486 H 172.54431 Z"
                        }
                    }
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

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width / 1.1
                    color: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant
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

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.modelData.shuffleSupported ? (root.modelData.shuffle ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest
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

                wavy: root.modelData.isPlaying
                wavesAmplitude: 2
                wavesFrequency: 12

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

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: root.modelData.loopSupported
                    cursorShape: root.modelData.loopSupported ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function nextLoopState() {
                        switch (root.modelData.loopState) {
                        case MprisLoopState.None:
                            root.modelData.loopState = MprisLoopState.Track;
                            break;
                        case MprisLoopState.Track:
                            root.modelData.loopState = MprisLoopState.Playlist;
                            break;
                        case MprisLoopState.Playlist:
                            root.modelData.loopState = MprisLoopState.None;
                            break;
                        }
                    }

                    onPressed: {
                        if (root.modelData.loopSupported)
                            nextLoopState();
                    }
                }

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width
                    color: root.modelData.loopSupported ? (root.modelData.loopState !== MprisLoopState.None ? Config.colors.on_primary : Config.colors.surface_variant) : Config.colors.surface_container_highest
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

                Text {
                    anchors.centerIn: parent

                    text: "&#xef8e;"
                    textFormat: Text.MarkdownText
                    font.family: "tabler-icons"
                    font.pixelSize: parent.width / 1.1
                    color: root.modelData.canGoNext ? Config.colors.secondary : Config.colors.surface_variant
                }
            }
        }
    }
}
