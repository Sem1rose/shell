import Quickshell
import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Item {
    id: root

    readonly property string name: "wallpaperselector"
    required property var parentWindow
    readonly property real topLeftRadius: 30
    readonly property real topRightRadius: 30
    readonly property real bottomLeftRadius: 50
    readonly property real bottomRightRadius: 50

    readonly property real margins: 12
    readonly property var avgWallImageWidth: {
        "shown": 180,
        "hidden": 120
    }
    property real m_avgWallImageWidth: avgWallImageWidth.hidden
    readonly property real largeWallImageWidth: a_avgWallImageWidth * 5 / 3
    readonly property real wallImageHeight: largeWallImageWidth * 9 / 16
    readonly property real smallWallImageWidth: a_avgWallImageWidth * 2 / 3

    property real scroll: 0
    property list<var> files: []

    signal close();
    // signal update();

    function show() {
        m_avgWallImageWidth = avgWallImageWidth.shown
        scrollBehavior.enabled = false
        scroll = 0
        scrollBehavior.enabled = true
        // update();
        forceActiveFocus();
        // listWallsProcess.exec(["ls", Config.superSecretStuff["wallpapersDir"]])
        listWallsProcess.exec(["sh", "-c", `ls ${Config.superSecretStuff["wallpapersDir"]} | shuf`])
    }
    function hide() {
        root.scroll = root._scroll
        m_avgWallImageWidth = avgWallImageWidth.hidden
    }
    function _selectWallpaper(index) {
        const path = `${Config.superSecretStuff["wallpapersDir"]}/${root.files[index]}`

        const context = {
            "file": path,
            "scheme": schemesDropdown.selectedItem().id
        }
        Quickshell.execDetached(["sh", "-c", `sleep 0.25; ${
            Config.superSecretStuff["wallpaperChangeCommand"].replace(/\{([^}]+)\}/g, (match, key) => {
               return key in context ? context[key] : match;
            })
        }`])

        close()
    }

    implicitWidth: (a_avgWallImageWidth + margins) * 3
    implicitHeight: mainLay.implicitHeight + 2 * margins

    property real a_avgWallImageWidth: m_avgWallImageWidth
    Behavior on a_avgWallImageWidth {
        NumberAnimation {
           	duration: 500

            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.3, 2.0, 0.25, 0.7, 1, 1]
        }
    }
    property real _scroll: scroll
    Behavior on _scroll {
        id: scrollBehavior

        SmoothedAnimation {
            maximumEasingTime: 500
            velocity: root.m_avgWallImageWidth * 2
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();
            event.accepted = true;
        } else if (event.key === Qt.Key_Left) {
            root.scroll = Math.max(0, Math.min(Math.floor(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth - root.m_avgWallImageWidth, root.m_avgWallImageWidth * (root.files.length - 1)))
        } else if (event.key === Qt.Key_Right) {
            root.scroll = Math.max(0, Math.min(Math.ceil(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth + root.m_avgWallImageWidth, root.m_avgWallImageWidth * (root.files.length - 1)))
        } else if (event.key === Qt.Key_Up) {
            root.scroll = 0
        } else if (event.key === Qt.Key_Down) {
            root.scroll = root.m_avgWallImageWidth * (root.files.length - 1)
        } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (root._scroll < root.scroll)
                root.scroll = Math.ceil(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth
            else if (root._scroll > root.scroll)
                root.scroll = Math.floor(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth
            else if ((root.scroll / root.m_avgWallImageWidth) % 1 > 0)
                root.scroll = Math.ceil(root.scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                _selectWallpaper(root.scroll / root.m_avgWallImageWidth)
        }
    }

    Process {
        id: listWallsProcess

        property list<var> files

        onStarted: {
            files = []
        }
        stdout: SplitParser {
            onRead: file => {
                if (file.endsWith("jpg"))
                    listWallsProcess.files.push(file)
            }
        }
        onExited: {
            root.files = files
            // root.files = files.map(value => ({ value, sort: Math.random() }))
            //     .sort((a, b) => a.sort - b.sort)
            //     .map(({ value }) => value)
        }
    }

    MouseArea {
        anchors.fill: parent
    }
    ColumnLayout {
        id: mainLay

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
                id: schemesDropdown

                parentWindow: root.parentWindow
                margins: radius
                implicitWidth: 135
                popupOpenOnSelected: false
                implicitHeight: radius * 2
                radius: root.topLeftRadius - root.margins
                model: [
                    {
                        "id": "scheme-tonal-spot",
                        "text": "Tonal Spot"
                    },
                    {
                        "id": "scheme-fruit-salad",
                        "text": "Fruit Salad",
                    },
                    {
                        "id": "scheme-content",
                        "text": "Content",
                    },
                    {
                        "id": "scheme-expressive",
                        "text": "Expressive",
                    },
                    {
                        "id": "scheme-fidelity",
                        "text": "Fidelity",
                    },
                    {
                        "id": "scheme-monochrome",
                        "text": "Monochrome",
                    },
                    {
                        "id": "scheme-neutral",
                        "text": "Neutral",
                    },
                    {
                        "id": "scheme-rainbow",
                        "text": "Rainbow",
                    },
                ]

                background: Config.colors.primary_container
                backgroundHovered: Config.colors.inverse_primary
                foreground: Config.colors.primary
                foregroundHovered: Config.colors.secondary
                separatorColor: Config.colors.inverse_primary
                popupBackground: Config.colors.surface_bright

                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                onSelected: id => {
                    const context = {
                        "file": "reload",
                        "scheme": id
                    }
                    Quickshell.execDetached(["sh", "-c", `sleep 0.1; ${Config.superSecretStuff["wallpaperChangeCommand"].replace(/\{([^}]+)\}/g, (match, key) => { return key in context ? context[key] : match;})}`])
                }
            }
        }

        MouseArea {
            Layout.fillWidth: true
            implicitHeight: root.wallImageHeight + 2 * root.margins

            onWheel: wheel => {
                const delta = (wheel.angleDelta.y === 0 ? 0 : wheel.angleDelta.y < 0 ? -1 : 1) * root.m_avgWallImageWidth / 2
                var _s;
                if (root._scroll < root.scroll)
                    _s = Math.ceil(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth
                else if (root._scroll > root.scroll)
                    _s = Math.floor(root._scroll / root.m_avgWallImageWidth) * root.m_avgWallImageWidth
                else
                    _s = root.scroll

                root.scroll = Math.max(0, Math.min(_s - delta, root.m_avgWallImageWidth * (root.files.length - 1)))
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

                        property int phase: modelData * root.m_avgWallImageWidth
                        property real progress: -(((root._scroll - phase) / root.m_avgWallImageWidth + 2) % 5) + 2 // 🥀
                        property int period: Math.ceil(((root._scroll - phase) / root.m_avgWallImageWidth - 2) / 5) // math
                        property int imageIndex: modelData + period * 5

                        y: root.margins
                        height: root.wallImageHeight
                        enabled: imageIndex >= 0 && imageIndex < root.files.length

                        function update() {
                            if (progress >= 1) {
                                const fract = 2 - progress

                                width = fract * root.smallWallImageWidth
                                x = container.width - root.margins / 2 - width

                                // image.alignment = Qt.AlignRight
                                image._x = 1
                                image.opacity = fract ** 2
                            } else if (progress >= 0) {
                                const fract = 1 - progress

                                width = root.smallWallImageWidth + fract * (root.largeWallImageWidth - root.smallWallImageWidth)
                                x = container.width - root.margins / 2 - width - fract * root.smallWallImageWidth

                                // image.alignment = Qt.AlignRight
                                image._x = progress / 2 + 0.5
                                image.opacity = 1
                            } else if (progress >= -1) {
                                const fract = progress + 1

                                width = root.smallWallImageWidth + fract * (root.largeWallImageWidth - root.smallWallImageWidth)
                                x = root.margins / 2 + fract * root.smallWallImageWidth

                                // image.alignment = Qt.AlignLeft
                                image._x = (progress + 1) / 2
                                image.opacity = 1
                            } else if (progress >= -2) {
                                const fract = progress + 2

                                width = fract * root.smallWallImageWidth
                                x = root.margins / 2

                                // image.alignment = Qt.AlignLeft
                                image._x = 0
                                image.opacity = fract ** 2
                            } else if (progress >= -3) {
                                width = 0
                                x = root.margins / 2

                                image.opacity = 0
                            }
                        }

                        Connections {
                            target: root

                            // function onUpdate() {
                            //     del.update();
                            // }
                            function onA_avgWallImageWidthChanged() {
                                del.update();
                            }
                            function on_ScrollChanged() {
                                del.update();
                            }
                        }

                        RoundedImage {
                            id: image

                            opacity: 0
                            retainWhileLoading: false
                            alignmentAnimations: false
                            radius: root.bottomLeftRadius - root.margins * 2
                            source: del.enabled? `${Config.superSecretStuff["wallpapersDir"]}/${root.files[del.imageIndex]}` : ""
                            sourceHeight: root.avgWallImageWidth.shown * 15 / 16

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
                                        root.scroll = Math.max(0, del.imageIndex) * root.m_avgWallImageWidth
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
