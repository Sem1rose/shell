import Quickshell
import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.widgets.scrollview
import qs.services
import "../../helpers/color.js" as Color

Item {
    id: root

    property var launcherHistory: ({})

    readonly property string name: "applauncher"
    property real margins: 14
    property real itemHeight: 110
    property real itemWidth: (mainLay.width - (maxColumns - 1) * flow.spacing) / maxColumns
    property int maxRows: 3
    property int maxColumns: 6

    property real topRightRadius: 35
    property real topLeftRadius: 35
    property real bottomRightRadius: 35
    property real bottomLeftRadius: 35

    property int selectedIndex: 0

    signal close();

    function show() {
        textInput.focus = true;
        textInput.text = "";
        selectedIndex = 0;
        flow.filterEntries();
    }
    function hide() {
    }
    function launchSelected() {
        const entry = entriesRepeater.model.values[root.selectedIndex];
        if (entry.runInTerminal) {
            const workingDir = entry.workingDirectory ? entry.workingDirectory : Quickshell.env("HOME");
            Quickshell.execDetached({
                "command": (["kitty", "--app-id", entry.id, "--working-directory", workingDir]).concat(entry.command),
                "workingDirectory": workingDir
            })
        } else
            entry.execute();

        if (root.launcherHistory[entry.id])
            root.launcherHistory[entry.id]++;
        else
            root.launcherHistory[entry.id] = 1;

        historyFileView.setText(JSON.stringify(root.launcherHistory))

        close();
    }

    implicitHeight: mainLay.height + 2 * margins
    implicitWidth: 650

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 500
            easing.type: Easing.OutElastic
            easing.period: 0.9
        }
    }

    onSelectedIndexChanged: {
        if (!scrollview.addScrollBar) return;

        const minViewboxPos = scrollview.contentY
        const maxViewboxPos = minViewboxPos + scrollview.height - root.itemHeight - root.maxRows * flow.spacing

        const selectedRow = Math.floor(root.selectedIndex / root.maxColumns)
        const selectedViewboxPos = root.itemHeight * selectedRow + flow.spacing * selectedRow

        if (selectedViewboxPos < minViewboxPos) {
            scrollviewContentYAnimation.stop();
            scrollviewContentYAnimation.to = selectedViewboxPos;
            scrollviewContentYAnimation.start();
        } else if (selectedViewboxPos > maxViewboxPos) {
            scrollviewContentYAnimation.stop();
            scrollviewContentYAnimation.to = root.itemHeight * Math.max(0, selectedRow - 2) + flow.spacing * Math.max(0, selectedRow - 2);
            scrollviewContentYAnimation.start();
        }
    }

    NumberAnimation {
        id: scrollviewContentYAnimation

    	target: scrollview
    	property: "contentY"
    	duration: 200
    	easing.type: Easing.OutExpo

        onFinished: {
            scrollview.returnToBounds();
        }
    }

    FileView {
        id: historyFileView

        path: Qt.resolvedUrl("../../data/app-launcher-history")

        printErrors: false

        watchChanges: true
        onFileChanged: {
            root.launcherHistory = JSON.parse(data());
        }
        onLoaded: {
            root.launcherHistory = JSON.parse(data());
        }

        onLoadFailed: error => {
            console.warn("Unable to read the app launcher history:", FileViewError.toString(error))

            Quickshell.execDetached(['sh', '-c', `echo "{}" > '${path.substring(7)}'`])
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            root.close();

            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    ScrollBar {
        scrollview: scrollview
        scrollHandleHeight: 100
        radius: implicitWidth / 2
        color: Config.colors.surface_bright
        implicitWidth: 6
        implicitHeight: scrollview.height * 4 / 5

        y: scrollview.y + scrollview.Layout.topMargin + (scrollview.height - implicitHeight) / 2
        anchors.right: root.right
        anchors.rightMargin: 4
    }

    ColumnLayout {
        id: mainLay

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.margins

        spacing: 0

        Rectangle {
            id: textInputContainer

            property real margins: (implicitHeight - textInput.font.pixelSize) / 2

            Layout.fillWidth: true
            implicitHeight: 50
            radius: root.topRightRadius - root.margins
            color: Config.colors.surface_bright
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
                        root.selectedIndex = Math.min(entriesRepeater.model.values.length - 1, root.selectedIndex + 1)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down) {
                        const selectedRow = Math.floor(root.selectedIndex / root.maxColumns)
                        const column = root.selectedIndex - selectedRow * root.maxColumns
                        if (selectedRow === flow.lastRowIndex)
                            root.selectedIndex = column
                        else
                            root.selectedIndex = Math.min(entriesRepeater.model.values.length - 1, root.selectedIndex + root.maxColumns)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up) {
                        const selectedRow = Math.floor(root.selectedIndex / root.maxColumns)
                        const column = root.selectedIndex - selectedRow * root.maxColumns
                        if (selectedRow === 0)
                            root.selectedIndex = Math.min(entriesRepeater.model.values.length - 1, flow.lastRowIndex * root.maxColumns + column)
                        else
                            root.selectedIndex = Math.min(entriesRepeater.model.values.length - 1, root.selectedIndex - root.maxColumns)

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.launchSelected();
                        event.accepted = true;
                    }
                }
            }
        }

        Scrollview {
            id: scrollview

            radius: root.bottomLeftRadius - root.margins
            color: "transparent"

            Layout.fillWidth: true
            Layout.maximumHeight: root.itemHeight * root.maxRows + flow.spacing * (root.maxRows - 1)
            Layout.preferredHeight: flow.implicitHeight
            Layout.topMargin: entriesRepeater.model.values.length > 0 ? 7 : 0

            Behavior on Layout.topMargin {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            Flow {
                id: flow

                property real lastRowIndex: Math.ceil(entriesRepeater.model.values.length / root.maxColumns) - 1

                width: scrollview.width
                spacing: 5
                add: Transition {
                    enabled: true
                    NumberAnimation { property: "x"; from: scrollview.width; duration: 200; easing.type: Easing.OutQuint }
                    NumberAnimation { property: "y"; from: scrollview.height; duration: 200; easing.type: Easing.OutQuint }
                }
                move: Transition {
                    enabled: true
                    NumberAnimation { properties: "x,y"; duration: 300; easing.type: Easing.OutQuint }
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

                    model: ScriptModel {
                        values: {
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
                        }

                        onValuesChanged: {
                            root.selectedIndex = Math.max(0, Math.min(values.length - 1, root.selectedIndex))
                        }
                    }

                    delegate: Rectangle {
                        id: del

                        required property DesktopEntry modelData
                        required property int index
                        property real margins: 8
                        property bool selected: index === root.selectedIndex

                        implicitWidth: root.itemWidth
                        implicitHeight: root.itemHeight
                        radius: root.bottomLeftRadius - root.margins
                        color: selected? (delMouseArea.containsMouse? Config.colors.on_primary_container : Config.colors.primary) : (delMouseArea.containsMouse? Config.colors.surface_container_high : Config.colors.surface_container)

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
                                if (mouse.button === Qt.RightButton) {
                                    // Object.values(Windows.popupsWindows)[0].openTrayItemPopupAt(del, "f", null, false)

                                    return
                                }
                                if (del.selected)
                                    root.launchSelected();
                                else
                                    root.selectedIndex = del.index
                            }
                        }

                        Rectangle {
                            implicitWidth: 50
                            implicitHeight: 50
                            radius: parent.radius - del.margins
                            color: del.selected? Config.colors.surface_bright : Config.colors.background

                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: del.margins

                            Image {
                                height: parent.implicitHeight - 10
                                width: parent.implicitWidth - 10
                                x: 5
                                y: 5

                                source: Quickshell.iconPath(del.modelData.icon, "unknown")
                            }
                        }

                        Rectangle {
                            implicitHeight: 40
                            radius: parent.radius - del.margins
                            color: del.selected? Config.colors.background : Config.colors.surface_container_highest

                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: del.margins
                            anchors.left: parent.left
                            anchors.leftMargin: del.margins
                            anchors.right: parent.right
                            anchors.rightMargin: del.margins

                            Text {
                                height: parent.height - 6
                                width: parent.width - 16
                                x: 8
                                y: 3

                                text: del.modelData.name
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                color: del.selected? Config.colors.primary : Color.modifyValue(Config.colors.surface_bright, 0.5)
                                font.pixelSize: 11
                                font.weight: del.selected? 700 : 600
                                font.family: "Lexend"
                            }
                        }
                    }
                }
            }
        }
    }
}
