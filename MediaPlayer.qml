import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Rectangle {
    id: root

    property bool hasPlayers: stack.numChildren > 0
    property var players: ({})

    color: Config.colors.surface_container_high
    implicitWidth: parent.width
    implicitHeight: mainContainer.implicitHeight

    anchors.bottom: parent.bottom

    ColumnLayout {
        id: mainContainer
        spacing: 0

        Item {
            implicitHeight: stack.implicitHeight
            implicitWidth: root.implicitWidth
            clip: true

            RowLayout {
                id: stack
                spacing: 0

                property string selectedPlayer: ""
                property double selectedIndex: 0
                property int numChildren: children.length - 1
                property double _selectedIndex: selectedIndex

                x: -_selectedIndex * root.implicitWidth

                onNumChildrenChanged: {
                    // var c = 0;
                    var diff = 0;
                    for (const [id, child] of stack.children.entries()) {
                        if (!child.modelData) {
                            diff++;
                            continue;
                        }
                        // c ++;

                        const name = child.modelData.identity;
                        if (name in root.players) {
                            if (root.players[name] !== id - diff) {
                                // moved
                                // console.log("moving", name, root.players[name], id - diff)
                                root.players[name] = id - diff;
                            }
                        } else {
                            // added
                            // console.log("adding", name, id - diff)
                            root.players[name] = id - diff;
                        }
                    }
                    for (const [name, pos] of Object.entries(root.players)) {
                        if (!stack.children.some(x => x.modelData?.identity === name)) {
                            // removed
                            // console.log("removing", name)
                            if (selectedPlayer == name && Object.keys(root.players).length > 1) {
                                if (Object.entries(root.players).some(([n, pos]) => n !== name && pos === root.players[name])) {
                                    // console.log("a")
                                    const [newName, newId] = Object.entries(root.players).find(([n, pos]) => n !== name && pos === root.players[name]);

                                    animation.enabled = false;
                                    selectedIndex = newId - 1;
                                    animation.enabled = true;

                                    selectedPlayer = newName;
                                } else {
                                    // console.log("b")

                                    const [newName, newId] = Object.entries(root.players).find(([n, pos]) => n !== name && pos === root.players[name] - 1);
                                    selectedPlayer = newName;
                                }
                                // console.log("replacing", name, "with", selectedPlayer)
                            }
                            delete root.players[name];
                        }
                    }

                    // console.log(numChildren, c, diff)
                    if (numChildren > 0) {
                        if (!selectedPlayer) {
                            selectedPlayer = Object.keys(root.players).find(key => root.players[key] === 0);
                        }

                        selectedIndex = root.players[selectedPlayer];
                    } else {
                        selectedPlayer = "";

                        selectedIndex = 0;
                    }
                }

                onSelectedPlayerChanged: {
                    if (selectedPlayer) {
                        // console.log("changing selected:", selectedPlayer, root.players[selectedPlayer], "/", numChildren);

                        selectedIndex = root.players[selectedPlayer];
                    }
                }

                Behavior on _selectedIndex {
                    id: animation

                    SpringAnimation {
                        spring: 18
                        damping: 1
                        mass: 2
                    }
                }

                Repeater {
                    model: Mpris.players

                    MediaControls {
                        implicitWidth: root.implicitWidth
                    }
                }
            }
        }

        Item {
            implicitHeight: tabBar.implicitHeight
            implicitWidth: tabBar.implicitWidth

            Layout.alignment: Qt.AlignLeft

            Layout.topMargin: 5
            Layout.bottomMargin: 5

            RowLayout {
                id: tabBar

                spacing: 5

                property real tabSize: 20

                x: -stack._selectedIndex * (tabSize + spacing) + (root.implicitWidth - tabSize) / 2

                Repeater {
                    model: Mpris.players

                    Rectangle {
                        id: rect

                        required property int index
                        required property MprisPlayer modelData

                        implicitHeight: tabBar.tabSize
                        implicitWidth: tabBar.tabSize

                        color: stack.selectedIndex == index ? Config.colors.primary_container : Config.colors.surface_container_lowest
                        radius: 5

                        Behavior on color {
                            ColorAnimation {
                                duration: 300
                                easing.type: Easing.OutCubic
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                stack.selectedPlayer = rect.modelData.identity;
                            }
                            cursorShape: Qt.PointingHandCursor
                        }

                        SvgIcon {
                            iconName: rect.modelData.identity.toLowerCase().includes("spotify") ? "spotify" : rect.modelData.identity.toLowerCase().includes("firefox") ? "firefox" : "play-arrow-rounded"
                            fillColor: stack.selectedIndex == rect.index ? Config.colors.on_primary_container : Config.colors.surface_container_highest
                            strokeWidth: 0

                            Behavior on fillColor {
                                ColorAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }

                            width: parent.width / 1.1
                            height: parent.width / 1.1
                            anchors.centerIn: parent
                        }
                    }
                }
            }
        }
    }
}
