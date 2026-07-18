import Quickshell.Widgets
import Quickshell.Services.Mpris

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

ClippingRectangle {
    id: root

    property bool hasPlayers: stack.numChildren > 0
    property var players: ({})
    required property var maxWidth

    color: Config.colors.surface_container_high
    implicitHeight: mainContainer.implicitHeight

    Component {
        id: controlsDelegate

        MediaControls {
            radius: root.radius
            maxWidth: root.maxWidth
            implicitWidth: root.implicitWidth
            bottomPadding: Math.max(0, tabsContainer.implicitHeight - margins / 2)
        }
    }

    Item {
        id: mainContainer

        clip: true
        implicitWidth: root.width
        implicitHeight: stack.implicitHeight

        Row {
            id: stack
            spacing: 0

            property string selectedPlayer: ""
            property double selectedIndex: -1
            property int numChildren: Mpris.players.values.length
            property double _selectedIndex: selectedIndex

            x: -(_selectedIndex % 1) * root.width

            onNumChildrenChanged: {
                for (const [id, modelData] of Mpris.players.values.entries()) {
                    const name = modelData.identity;
                    if (name in root.players) {
                        if (root.players[name][0] !== id) {
                            // console.log("moving", name, root.players[name][0], id)
                            root.players[name] = [id, root.players[name][1]];
                        }
                    } else {
                        // console.log("adding", name, id)
                        const controlsObject = controlsDelegate.createObject(stack, {
                            modelData: modelData
                        })
                        root.players[name] = [id, controlsObject];
                    }
                }
                for (const [name, [pos, controlsObject]] of Object.entries(root.players)) {
                    if (!Mpris.players.values.some(x => x.identity === name)) {
                        // console.log("removing", name)
                        if (selectedPlayer == name && Object.keys(root.players).length > 1) {
                            if (Object.entries(root.players).some(([n, [pos, _]]) => n !== name && pos === root.players[name][0])) {
                                // console.log("a")
                                const [newName, [newId, _]] = Object.entries(root.players).find(([n, [pos, _]]) => n !== name && pos === root.players[name][0]);

                                selectedIndex = newId - 1;
                                selectedPlayer = newName;
                            } else {
                                // console.log("b")

                                const [newName, newId] = Object.entries(root.players).find(([n, [pos, _]]) => n !== name && pos === root.players[name][0] - 1);
                                selectedPlayer = newName;
                            }
                            // console.log("replacing", name, "with", selectedPlayer)
                        }
                        root.players[name][1].destroy()
                        delete root.players[name];
                    }
                }

                if (numChildren > 0) {
                    if (!selectedPlayer) {
                        selectedPlayer = Object.keys(root.players).find(key => root.players[key][0] === 0);
                    }

                    selectedIndex = root.players[selectedPlayer][0];
                } else {
                    selectedPlayer = "";

                    selectedIndex = 0;
                }

                updateVisible();
            }
            onSelectedPlayerChanged: {
                if (selectedPlayer) {
                    // console.log("changing selected:", selectedPlayer, root.players[selectedPlayer][0], "/", numChildren);

                    selectedIndex = root.players[selectedPlayer][0];
                }
            }
            on_SelectedIndexChanged: {
                updateVisible();
            }

            function updateVisible() {
                for (const child of stack.children) {
                    child.visible = false;
                }

                Object.entries(root.players).find(([__, [pos, _]]) => pos === Math.max(0, Math.floor(_selectedIndex)))[1][1].visible = true;
                if (Math.floor(_selectedIndex) !== _selectedIndex)
                    Object.entries(root.players).find(([__, [pos, _]]) => pos === Math.min(numChildren - 1, Math.floor(_selectedIndex)))[1][1].visible = true;
            }

            Behavior on _selectedIndex {
                SpringAnimation {
                    spring: 18
                    damping: 1
                    mass: 2
                }
            }
        }
    }

    Item {
        id: tabsContainer

        implicitWidth: root.width
        implicitHeight: Mpris.players.values.length > 1 ? tabBar.tabSize : 0

        anchors.bottom: mainContainer.bottom
        anchors.bottomMargin: 5

        clip: true

        Behavior on implicitHeight {
            NumberAnimation {
               	duration: 500
                easing.type: Easing.OutElastic
                easing.period: 0.8
                easing.amplitude: 0.7
            }
        }

        RowLayout {
            id: tabBar

            property real tabSize: 22

            spacing: 5
            x: -stack._selectedIndex * (tabSize + spacing) + (root.implicitWidth - tabSize) / 2

            Repeater {
                model: Mpris.players

                Icon {
                    id: icon

                    required property int index
                    required property MprisPlayer modelData
                    readonly property bool selected: stack.selectedIndex == index

                    radius: 5
                    scale: 0.8
                    implicitWidth: selected ? tabBar.tabSize : tabBar.tabSize * 4 / 5
                    implicitHeight: implicitWidth
                    backgroundColor: selected ? Config.colors.primary_container : Config.colors.surface_container_lowest
                    foregroundColor: selected ? Config.colors.on_primary_container : Config.colors.surface_variant
                    icon: modelData.identity.toLowerCase().includes("spotify") ? "spotify" : modelData.identity.toLowerCase().includes("firefox") ? "firefox" : "play"

                    Behavior on foregroundColor {
                        ColorAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on backgroundColor {
                        ColorAnimation {
                            duration: 300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on implicitWidth {
                        NumberAnimation {
                           	duration: 200
                            easing.type: Easing.OutElastic
                            easing.period: 0.8
                            easing.amplitude: 0.7
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            stack.selectedPlayer = icon.modelData.identity;
                        }
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
