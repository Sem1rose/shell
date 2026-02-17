import Quickshell
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules

Item {
    id: root

    property real margins: 13
    property real itemHeight: 110
    property real itemWidth: (columnLay.width - (maxColumns - 1) * flow.spacing) / maxColumns
    property int maxRows: 3
    property int maxColumns: 6

    property real topRightRadius: 35
    property real topLeftRadius: 35
    property real bottomRightRadius: 35
    property real bottomLeftRadius: 35

    signal close();

    function show() {
        textInput.focus = true;
        textInput.text = ""
    }
    function hide() {
    }

    implicitHeight: columnLay.height + 2 * margins
    implicitWidth: columnLay.width + 2 * margins

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutElastic
            easing.period: 0.9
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

    ColumnLayout {
        id: columnLay

        width: 600
        anchors.top: parent.top
        anchors.topMargin: root.margins
        anchors.left: parent.left
        anchors.leftMargin: root.margins

        spacing: 7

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

                cursorVisible: true
                selectedTextColor: Config.colors.tertiary
                selectionColor: Config.colors.primary_container


                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Left) {

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Right) {

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up) {

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down) {

                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return) {

                        event.accepted = true;
                    }
                }
            }
        }

        Flow {
            id: flow

            Layout.fillWidth: true
            Layout.maximumHeight: root.itemHeight * root.maxRows + spacing * (root.maxRows - 1)
            spacing: 5
            clip: true
            add: Transition {
                enabled: true
                NumberAnimation { properties: "x,y"; duration: 300; easing.type: Easing.OutQuint }
            }
            move: Transition {
                enabled: true
                NumberAnimation { properties: "x,y"; duration: 300; easing.type: Easing.OutQuint }
            }

            Repeater {
                model: ScriptModel {
                    values: [...DesktopEntries.applications.values].sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase())).filter(entry => textInput.text === "" ? true : (entry.name.toLowerCase() + entry.genericName.toLowerCase() + entry.id + entry.keywords.map(x => x.toLowerCase()).join(" ") + entry.categories.map(x => x.toLowerCase()).join(" ")).includes(textInput.text.toLowerCase()))
                }

                delegate: Rectangle {
                    id: del

                    required property DesktopEntry modelData

                    implicitWidth: root.itemWidth
                    implicitHeight: root.itemHeight
                    radius: root.bottomLeftRadius - root.margins

                    Text {
                        anchors.centerIn: parent

                        text: del.modelData.name
                    }
                }
            }
        }
    }
}
