import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Layouts

import qs.widgets
import qs.services
import qs.widgets.progress
import "../helpers/color.js" as Color
import "../helpers/time.js" as Time

RoundedImage {
    id: root

    required property MprisPlayer modelData
    property real margins: 20
    property string artworkUrl
    property string artworkPath
    property real bottomPadding: 35

    // blur: 28
    // contrast: 0.1
    // brightness: 0
    vertical: true
    colorization: 0.4
    alignment: Qt.AlignCenter
    sourceWidth: implicitWidth
    alignmentAnimations: false
    colorizationColor: Config.colors.on_primary
    implicitHeight: columnLay.implicitHeight + margins + bottomPadding

    onImageLoaded: {
        if (status !== Image.Ready)
            root.downloadArtwork();
    }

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

        root.source = artworkPath;
    }

    function downloadArtwork() {
        if (artworkUrl !== "") {
            console.log("downloading ", artworkUrl);
            artworkDownloader.running = true;
        } else {
            root.source = "";
        }
    }

    // NumberAnimation {
    //     target: root

    //     to: 1.0
    //     from: 0
    //     running: true
    //     property: "_y"
    //     duration: 50000
    //     easing.type: Easing.InOutQuad
    //     paused: !root.modelData.isPlaying

    //     onFinished: {
    //         if (from === 0) {
    //             from = 1.0
    //             to = 0
    //         } else {
    //             from = 0
    //             to = 1.0
    //         }
    //         running = true
    //     }
    // }

    Process {
        id: artworkDownloader
        workingDirectory: ".cache/artworks"

        onExited: status => {
            if (status === 0) {
                console.log("downloaded", root.artworkUrl, "successfully!", root.artworkPath);

                root.source = "";
                root.source = root.artworkPath;
            } else {
                root.source = "";
                console.error("error downloading", root.artworkUrl, root.artworkPath);
            }
        }

        command: ["curl", "-s", root.artworkUrl, "-o", root.artworkPath]
    }

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            orientation: Gradient.Horizontal

            GradientStop { position: 0.0; color: Color.changeOpacity(Config.colors.surface_variant, 0.8) }
            GradientStop { position: 0.5; color: Color.changeOpacity(Config.colors.surface_variant, 0) }
            GradientStop { position: 1.0; color: Color.changeOpacity(Config.colors.surface_variant, 0.8) }
        }
    }

    ColumnLayout {
        id: columnLay
        spacing: 10

        implicitWidth: root.implicitWidth - root.margins * 2

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: root.margins

        ColumnLayout {
            Layout.preferredWidth: parent.implicitWidth

            Text {
                text: root.modelData.identity || "unknown"
                font.weight: 600
                font.pixelSize: 10
                font.family: "Lexend"
                color: Config.colors.secondary

                elide: Text.ElideRight
                Layout. fillWidth: true
            }
            Text {
                text: root.modelData.trackTitle
                color: Config.colors.primary
                font.family: "lexend"
                font.weight: 600
                font.pixelSize: 18

                elide: Qt.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: (root.modelData.trackArtist || "Unknown") + " - " + (root.modelData.trackAlbum || "Unknown")
                color: Config.colors.tertiary
                font.family: "lexend"
                font.pixelSize: 12
                font.weight: 600

                elide: Qt.ElideRight
                Layout. fillWidth: true
            }
        }


        WavyScale {
            id: progressBar

            size: 0
            progress: 0
            thickness: 5
            handleMargin: 4
            handleLength: 10
            handleThickness: 6
            liveChanges: false
            wavesFrequency: 18
            wavesPhaseSpeed: 0.6
            wavy: wavesAmplitude > 0
            wavesAmplitude: root.modelData.isPlaying ? 2 : 0
            cursorShape: root.modelData.canSeek ? Qt.PointingHandCursor : Qt.ForbiddenCursor

            Layout.fillWidth: true

            Behavior on wavesAmplitude {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutQuad
                }
            }

            Timer {
                running: root.modelData.playbackState == MprisPlaybackState.Playing
                interval: 250
                repeat: true
                onTriggered: {
                    if (!progressBar.interacting)
                        progressBar.progress = root.modelData.position / (!root.modelData.lengthSupported && root.modelData.length === 0 ? 1 : root.modelData.length);
                }
            }

            onValueChanged: value => {
                if (root.modelData.lengthSupported)
                    root.modelData.position = value * root.modelData.length;
            }

            Text {
                text: {
                    const length = root.modelData.length
                    const prog = progressBar._prog * length

                    if (!root.modelData.lengthSupported && root.modelData.length === 0)
                        return ""

                    const [lengthHours, lengthMins, lengthSecs] = Time.secsToDuration(length);
                    const [hours, mins, secs] = Time.secsToDuration(prog);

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
                anchors.top: parent.bottom
                anchors.left: parent.left
                anchors.topMargin: 4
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
                anchors.top: parent.bottom
                anchors.right: parent.right
                anchors.topMargin: 4
            }
        }

        RowLayout {
            spacing: 8
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 8

            Icon {
                radius: 8
                scale: 0.8
                implicitHeight: 25
                implicitWidth: implicitHeight
                icon: root.modelData.shuffle ? "shuffle-on" : "shuffle-off"
                foregroundColor: !root.modelData.shuffleSupported ? Config.colors.surface_variant : root.modelData.shuffle ? Config.colors.on_primary  : Config.colors.secondary
                backgroundColor: !root.modelData.shuffleSupported || !root.modelData.shuffle ? Color.changeOpacity(Config.colors.primary, 0) : Config.colors.primary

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
            Icon {
                radius: 8
                icon: "previous"
                implicitHeight: 25
                implicitWidth: implicitHeight
                foregroundColor: root.modelData.canGoPrevious ? Config.colors.secondary : Config.colors.surface_variant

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
                enabled: root.modelData.canTogglePlaying

                scale: 0.75
                hAlignIcon: true
                implicitWidth: 45
                implicitHeight: 35
                icon: root.modelData.isPlaying ? "pause" : "play"
                backgroundColor: root.modelData.isPlaying ? Config.colors.primary : Config.colors.primary_container
                foregroundColor: root.modelData.isPlaying ? Config.colors.on_primary : (playPauseMouseArea.containsMouse ? Config.colors.primary : Config.colors.secondary)
                radius: root.modelData.isPlaying ? (playPauseMouseArea.containsMouse ? 16 : 14) : (playPauseMouseArea.containsMouse ? implicitHeight / 2 - 2 : implicitHeight / 2)

                Behavior on radius {
                    NumberAnimation {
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
                Behavior on foregroundColor {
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
            Icon {
                radius: 8
                icon: "next"
                implicitHeight: 25
                implicitWidth: implicitHeight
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
            Icon {
                radius: 8
                scale: 0.8
                implicitHeight: 25
                implicitWidth: implicitHeight
                icon: root.modelData.loopState === MprisLoopState.Track ? "repeat-one" : "repeat"
                foregroundColor: !root.modelData.loopSupported ? Config.colors.surface_variant : root.modelData.loopState === MprisLoopState.None ? Config.colors.secondary : Config.colors.on_primary
                backgroundColor: !root.modelData.loopSupported || root.modelData.loopState === MprisLoopState.None ? Color.changeOpacity(Config.colors.primary, 0) : Config.colors.primary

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
        }
    }
}
