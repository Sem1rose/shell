import Quickshell
import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.widgets.scrollview
import qs.services

Item {
    id: root

    property list<var> emojis: []
    required property var parentWindow
    readonly property string name: "emojipicker"

    property int maxRows: 5
    property real margins: 14
    property var history: ({})
    property real itemSize: 45
    property int maxColumns: 7

    property real topLeftRadius: 32
    property real topRightRadius: 32
    property real bottomLeftRadius: 32
    property real bottomRightRadius: 32

    property int page: 0
    property int selectedIndex: 0
    property alias scroll: scrollview.contentY

    implicitWidth: mainLay.implicitWidth + 2 * margins
    implicitHeight: mainLay.implicitHeight + 2 * margins

    signal close();

    function show() {
        textInput.focus = true;
        selectedIndex = 0;
    }
    function hide() {
    }
    function select() {
        close()
    }

    onScrollChanged: {

    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            close();

            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    // Timer {
    //     repeat: true
    //     running: true
    //     interval: 400

    //     onTriggered: {
    //         console.log(JSON.stringify(root.emojis[0]))
    //     }
    // }

    FileView {
        printErrors: false
        watchChanges: true
        path: Qt.resolvedUrl("../../data/emojis-list.json")

        onLoaded: {
            root.emojis = JSON.parse(data()).splice(0, 100);
        }
        onFileChanged: {
            root.emojis = JSON.parse(data());
        }
    }

    FileView {
        id: historyFileView

        path: Qt.resolvedUrl("../../data/history/emoji-picker")

        printErrors: false

        watchChanges: true
        onFileChanged: {
            root.history = JSON.parse(data());
        }
        onLoaded: {
            root.history = JSON.parse(data());
        }

        onLoadFailed: error => {
            console.warn("Unable to read the emoji picker history:", FileViewError.toString(error))

            Quickshell.execDetached(['sh', '-c', `echo "{}" > '${path.substring(7)}'`])
        }
    }


    ColumnLayout {
        id: mainLay

        spacing: 0
        anchors.centerIn: parent

        Rectangle {
            id: textInputContainer

            property real margins: (implicitHeight - textInput.font.pixelSize) / 2

            implicitHeight: root.itemSize
            Layout.fillWidth: true
            color: Config.colors.surface_bright
            radius: root.topRightRadius - root.margins
            border {
                color: Config.colors.primary
                width: 3
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor

                onClicked: {
                    textInput.forceActiveFocus();
                }
            }

            TextInput {
                id: textInput

                anchors.top: parent.top
                anchors.topMargin: textInputContainer.margins
                anchors.left: parent.left
                anchors.leftMargin: textInputContainer.margins

                clip: true
                width: parent.width - textInputContainer.margins * 2
                height: parent.implicitHeight - textInputContainer.margins * 2

                font.weight: 700
                font.pixelSize: 15
                font.family: "Lexend"
                color: Config.colors.primary
                leftPadding: 1

                cursorVisible: true
                selectedTextColor: Config.colors.tertiary
                selectionColor: Config.colors.primary_container

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Left) {
                        root.selectedIndex = Math.max(0, root.selectedIndex - 1)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Right) {
                        root.selectedIndex = Math.min(entriesRepeater.model.length - 1, root.selectedIndex + 1)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down) {
                        const selectedRow = Math.floor(root.selectedIndex / root.maxColumns)
                        const column = root.selectedIndex - selectedRow * root.maxColumns
                        if (selectedRow === flow.lastRowIndex)
                            root.selectedIndex = column
                        else
                            root.selectedIndex = Math.min(entriesRepeater.model.length - 1, root.selectedIndex + root.maxColumns)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up) {
                        const selectedRow = Math.floor(root.selectedIndex / root.maxColumns)
                        const column = root.selectedIndex - selectedRow * root.maxColumns
                        if (selectedRow === 0)
                            root.selectedIndex = Math.min(entriesRepeater.model.length - 1, flow.lastRowIndex * root.maxColumns + column)
                        else
                            root.selectedIndex = Math.min(entriesRepeater.model.length - 1, root.selectedIndex - root.maxColumns)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.select();
                        event.accepted = true;
                    }
                }
            }
        }

        Scrollview {
            id: scrollview

            color: "transparent"
            radius: root.bottomLeftRadius - root.margins
            implicitWidth: (root.itemSize + flow.spacing) * root.maxColumns - flow.spacing

            Layout.preferredHeight: flow.implicitHeight
            Layout.alignment: Qt.AlignTop | Qt.AlignHCenter
            Layout.topMargin: entriesRepeater.model.length > 0 ? 10 : 0
            Layout.maximumHeight: root.itemSize * root.maxRows + flow.spacing * (root.maxRows - 1)

            Behavior on Layout.topMargin {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Flow {
                id: flow

                property real lastRowIndex: Math.ceil(entriesRepeater.model.length / root.maxColumns) - 1

                spacing: 8
                width: scrollview.width
                add: Transition {
                    enabled: true
                    NumberAnimation { property: "x"; from: scrollview.width / 2; duration: 200; easing.type: Easing.OutQuint }
                    NumberAnimation { property: "y"; from: scrollview.height / 2; duration: 200; easing.type: Easing.OutQuint }
                }
                move: Transition {
                    enabled: true
                    NumberAnimation { properties: "x,y"; duration: 200; easing.type: Easing.OutQuint }
                }

                function filterEntries() {
                    entriesRepeater.model.values = Qt.binding(() => {
                        return [...DesktopEntries.applications.values]
                            .sort((a, b) => {
                                const aScore = root.launcherHistory[a.id];
                                const bScore = root.launcherHistory[b.id];

                                if (aScore > bScore || (aScore && !bScore))
                                    return -1;
                                else if (bScore > aScore || (bScore && !aScore))
                                    return 1;
                                else
                                    return a.name.toLowerCase().localeCompare(b.name.toLowerCase());
                            })
                            .filter(entry => textInput.text === "" ? true : (entry.name.toLowerCase() + entry.genericName.toLowerCase() + entry.id + entry.keywords.map(x => x.toLowerCase()).join(" ") + entry.categories.map(x => x.toLowerCase()).join(" ")).includes(textInput.text.toLowerCase()))
                    })

                    root.selectedIndex = Math.max(0, Math.min(entriesRepeater.model.values.length - 1, root.selectedIndex))
                }

                Repeater {
                    id: entriesRepeater

                    model: {
                        return root.emojis
                    }

                    delegate: Rectangle {
                        id: del

                        property real margins: 7
                        required property int index
                        required property var modelData
                        property bool selected: index === root.selectedIndex

                        implicitWidth: root.itemSize
                        implicitHeight: root.itemSize
                        radius: root.bottomLeftRadius - root.margins
                        color: selected? (delMouseArea.containsMouse? Config.colors.surface_bright : Config.colors.surface_variant) : (delMouseArea.containsMouse? Config.colors.surface_container_high : Config.colors.surface_container)
                        border {
                            color: selected? Config.colors.primary : "transparent"
                            width: 3
                        }

                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.OutQuint
                            }
                        }

                        MouseArea {
                            id: delMouseArea

                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton

                            onClicked: mouse => {
                                if (del.selected)
                                    root.select();
                                else
                                    root.selectedIndex = del.index
                            }
                        }

                        Text {
                            x: del.margins
                            y: del.margins
                            width: parent.width - 2 * del.margins
                            height: parent.height - 2 * del.margins

                            font.pixelSize: height
                            font.family: "noto emoji"

                            text: del.modelData.emoji || ""
                        }
                    }
                }
            }
        }
    }
}
