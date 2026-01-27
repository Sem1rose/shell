import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts

WrapperItem {
    id: root

    required property MprisPlayer modelData
    property string artworkUrl
    property string artworkPath: "image-off.svg"

    margin: 15
    bottomMargin: 0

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

        if (artworkUrl.startsWith("file://"))
            artworkPath = artworkUrl.replace("file://", "");
        else
            artworkPath = "/home/semirose/.cache/artworks/" + artworkUrl.split("/")[artworkUrl.split("/").length - 1];

        artwork.source = artworkPath;
    }

    function downloadArtwork() {
        if (!artwork.isImageLoaded(artworkPath)) {
            // artwork.source = "image-off.svg";

            console.log("downloading ", artworkUrl);
            artworkDownloader.running = true;
        }
    }

    Process {
        id: artworkDownloader
        workingDirectory: ".cache/artworks"

        onExited: exitStatus => {
            if (exitStatus === 0) {
                console.log("downloaded", root.artworkUrl, "successfully!", root.artworkPath);
                artwork.source = root.artworkPath;
            } else {
                artwork.source = "image-off.svg";
                console.error("error downloading", root.artworkUrl, root.artworkPath);
            }
        }

        command: ["curl", "-s", root.artworkUrl, "-o", root.artworkPath]
    }

    implicitHeight: columnLay.implicitHeight + margin
    ColumnLayout {
        id: columnLay
        spacing: 0

        RowLayout {
            spacing: 10
            Layout.preferredWidth: root.implicitWidth

            RoundedImage {
                id: artwork

                onImageLoaded: {
                    root.downloadArtwork();
                }

                source: "image-off.svg"
                implicitHeight: 125
                implicitWidth: 125

                radius: 20
            }

            Column {
                Layout.topMargin: 9
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignLeft

                Text {
                    text: root.modelData.trackTitle
                    font.bold: true
                    font.pixelSize: 18

                    elide: Qt.ElideRight
                }
                Text {
                    text: root.modelData.trackArtist + " - " + root.modelData.trackAlbum
                    font.pixelSize: 10

                    elide: Qt.ElideRight
                }
            }

            Rectangle {
                color: "red"

                implicitHeight: 65
                implicitWidth: 65
                radius: root.modelData.isPlaying ? (children[0].containsMouse ? 23 : 20) : (children[0].containsMouse ? implicitHeight / 2 - 3 : implicitHeight / 2)
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                enabled: root.modelData.canTogglePlaying

                Behavior on radius {
                    NumberAnimation {
                        duration: 100
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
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
    }
}
