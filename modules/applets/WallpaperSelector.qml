import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Item {
    id: root

    required property var parentWindow
    readonly property string name: "wallpaperSelector"
    readonly property real topLeftRadius: 30
    readonly property real topRightRadius: 30
    readonly property real bottomLeftRadius: 50
    readonly property real bottomRightRadius: 50
    readonly property real margins: 12

    property real scroll: 0
    readonly property real avgWallImageWidth: 180
    readonly property real largeWallImageWidth: avgWallImageWidth * 5 / 3
    readonly property real smallWallImageWidth: avgWallImageWidth * 2 / 3

    signal close();
    signal update();

    function show() {
        scroll = 0
        update();
    }
    function hide() {
        scroll = 0
    }
    function _selectWallpaper(index) {
        close()
    }

    implicitHeight: 250
    implicitWidth: (avgWallImageWidth + margins) * 3

    Behavior on scroll {
        NumberAnimation {
           	duration: 200
           	easing.type: Easing.OutQuad
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();

            event.accepted = true;
        }
    }

    ColumnLayout {
        spacing: root.margins
        x: root.margins
        y: root.margins
        width: parent.implicitWidth - root.margins * 2
        height: parent.implicitHeight - root.margins * 2

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root.margins / 2

            Text {
                text: "Wallpapers"
                color: Config.colors.primary
                font.weight: 700
                font.pixelSize: 24
                font.family: "Lexend"
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignLeft
                Layout.leftMargin: root.margins / 2
            }
            Dropdown {
                parentWindow: root.parentWindow
                margins: radius
                implicitWidth: 100
                popupOpenOnSelected: false
                implicitHeight: radius * 2
                radius: root.topLeftRadius - root.margins

                background: Config.colors.primary_container
                backgroundHovered: Config.colors.inverse_primary
                foreground: Config.colors.primary
                foregroundHovered: Config.colors.secondary
                separatorColor: Config.colors.inverse_primary
                popupBackground: Config.colors.surface_bright

                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            }
        }

        MouseArea {
            Layout.fillWidth: true
            Layout.fillHeight: true

            onWheel: wheel => {
                root.scroll = Math.max(0, Math.min(root.scroll - wheel.angleDelta.y / 120 * root.avgWallImageWidth / 3, root.avgWallImageWidth * 9))
            }

            Rectangle {
                id: container

                color: Config.colors.surface_container_high
                radius: root.bottomLeftRadius - root.margins

                anchors.fill: parent

                Repeater {
                    model: [-2, -1, 0, 1, 2]

                    Item {
                        id: del

                        required property int modelData
                        required property int index

                        property int phase: modelData * root.avgWallImageWidth
                        property real progress: -(((root.scroll - phase) / root.avgWallImageWidth + 2) % 5) + 2 // 🥀
                        property int period: Math.ceil(((root.scroll - phase) / root.avgWallImageWidth - 2) / 5) // math
                        property int imageIndex: modelData + period * 5

                        y: root.margins
                        height: parent.height - root.margins * 2
                        enabled: imageIndex >= 0 && imageIndex < 10

                        function update() {
                            image.opacity = 0
                            if (progress >= 1) {
                                const fract = 2 - progress
                                width = fract * root.smallWallImageWidth
                                x = container.width - root.margins / 2 - width
                                image.opacity = fract ** 2
                            } else if (progress >= 0) {
                                image.opacity = 1
                                const fract = 1 - progress
                                width = root.smallWallImageWidth + fract * (root.largeWallImageWidth - root.smallWallImageWidth)
                                x = container.width - root.margins / 2 - width - fract * root.smallWallImageWidth
                            } else if (progress >= -1) {
                                image.opacity = 1
                                const fract = progress + 1
                                width = root.smallWallImageWidth + fract * (root.largeWallImageWidth - root.smallWallImageWidth)
                                x = root.margins / 2 + fract * root.smallWallImageWidth
                            } else if (progress >= -2) {
                                const fract = progress + 2
                                width = fract * root.smallWallImageWidth
                                x = root.margins / 2
                                image.opacity = fract ** 2
                            } else if (progress >= -3) {
                                image.opacity = 0
                                width = 0
                                x = root.margins / 2
                            }
                        }

                        Connections {
                            target: root

                            function onUpdate() {
                                del.update();
                            }
                            function onScrollChanged() {
                                del.update();
                            }
                        }

                        RoundedImage {
                            id: image

                            opacity: 0
                            radius: root.bottomLeftRadius - root.margins * 2
                            source: del.enabled? `../data/icons/${del.imageIndex}.svg` : ""

                            anchors.fill: parent
                            anchors.leftMargin: root.margins / 2
                            anchors.rightMargin: root.margins / 2

                            MouseArea {
                                anchors.fill: parent
                                enabled: del.enabled
                                hoverEnabled: enabled
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (del.progress === 0)
                                        root._selectWallpaper(del.imageIndex)
                                    else
                                        root.scroll = Math.max(0, del.imageIndex) * root.avgWallImageWidth
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
