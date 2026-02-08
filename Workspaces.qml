import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

import qs.services

WrapperMouseArea {
    id: wrapper

    anchors.fill: parent
    anchors.leftMargin: wrapper.margin
    anchors.rightMargin: wrapper.margin

    readonly property double margin: 10
    property double buttonsWidth
    Behavior on buttonsWidth {
        SpringAnimation {
            spring: 18
            damping: 0.6
            mass: 3
        }
    }

    onWheel: wheel => {
        if (wheel.angleDelta.y < 0) {
            Niri.nextWorkspace();
        } else {
            Niri.previousWorkspace();
        }

        wheel.accepted = true;
    }

    RowLayout {
        id: root
        spacing: 4

        property var workspaceButtons: ({})

        readonly property int numPersistantButtons: 6
        readonly property double normalWidth: 11
        readonly property double selectedWidth: 32

        Component {
            id: delegate

            WrapperMouseArea {
                id: wrapper

                required property var modelData
                property real h: root.normalWidth

                implicitHeight: parent.height
                implicitWidth: root.normalWidth

                topMargin: (implicitHeight - h) / 2
                bottomMargin: (implicitHeight - h) / 2

                Behavior on implicitWidth {
                    SpringAnimation {
                        spring: 8
                        damping: 0.4
                        mass: 2
                    }
                }
                Behavior on topMargin {
                    SpringAnimation {
                        spring: 7
                        damping: 0.2
                        mass: 1
                    }
                }
                Behavior on bottomMargin {
                    SpringAnimation {
                        spring: 7
                        damping: 0.2
                        mass: 1
                    }
                }

                onClicked: {
                    Niri.switchToWorkspace(wrapper.modelData.idx);
                }
                cursorShape: Qt.PointingHandCursor

                HoverHandler {
                    id: hoverHandler
                }

                states: [
                    State {
                        name: "hovered-selected"
                        when: modelData.isFocused && hoverHandler.hovered
                        PropertyChanges {
                            wrapper.topMargin: (implicitHeight - h) / 2 - 1
                            wrapper.bottomMargin: (implicitHeight - h) / 2 - 1
                            wrapper.implicitWidth: root.selectedWidth

                            rect.color: modelData.idx > root.numPersistantButtons ? Config.colors.on_tertiary_container : Config.colors.on_primary_container
                        }
                    },
                    State {
                        name: "hovered"
                        when: hoverHandler.hovered
                        PropertyChanges {
                            wrapper.topMargin: (implicitHeight - h) / 2 - 4
                            wrapper.bottomMargin: (implicitHeight - h) / 2 + 4
                        }
                    },
                    State {
                        name: "selected"
                        when: modelData.isFocused
                        PropertyChanges {
                            rect.color: modelData.idx > root.numPersistantButtons ? Config.colors.tertiary : Config.colors.primary
                            wrapper.implicitWidth: root.selectedWidth
                        }
                    },
                    State {
                        name: "urgent-hovered"
                        when: modelData.isUrgent && hoverHandler.hovered
                        PropertyChanges {
                            wrapper.h: wrapper.h + 5
                            rect.color: Config.colors.error
                        }
                    },
                    State {
                        name: "urgent"
                        when: modelData.isUrgent
                        PropertyChanges {
                            rect.color: Config.colors.error_container
                        }
                    },
                    State {
                        name: "empty"
                        when: !modelData.isOccupied
                        PropertyChanges {
                            rect.color: Config.colors.surface_container_low
                        }
                    }
                ]

                Rectangle {
                    id: rect

                    radius: wrapper.modelData.idx > root.numPersistantButtons ? height / 4 : height / 2
                    color: wrapper.modelData.idx > root.numPersistantButtons ? Config.colors.tertiary : Config.colors.secondary

                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                        }
                    }
                }
            }
        }

        Component.onCompleted: {
            updateWorkspaces();
        }
        Connections {
            target: Niri
            function onWorkspaceChanged() {
                root.updateWorkspaces();
            }
        }

        function updateWorkspaces() {
            for (var i = 1; i <= numPersistantButtons; i++) {
                if (!workspaceButtons[i]) {
                    var button = delegate.createObject(root, {
                        modelData: ({
                                "id": 0,
                                "idx": i,
                                "name": "",
                                "isFocused": false,
                                "isUrgent": false,
                                "isOccupied": false
                            })
                    });
                    workspaceButtons[i] = button;
                }
            }

            for (var i = 0; i < Niri.workspaces.length; i++) {
                const workspace = Niri.workspaces[i];

                if (workspaceButtons[workspace.idx]) {
                    workspaceButtons[workspace.idx].modelData = workspace;
                } else {
                    var button = delegate.createObject(root, {
                        modelData: workspace
                    });
                    workspaceButtons[workspace.idx] = button;
                }
            }

            for (var [idx, but] of Object.entries(workspaceButtons)) {
                if (!Niri.workspaces.some(x => x.idx == idx)) {
                    if (idx > numPersistantButtons) {
                        but.destroy();
                        delete workspaceButtons[idx];
                    } else {
                        workspaceButtons[idx].modelData = ({
                                "id": 0,
                                "idx": i + 1,
                                "name": "",
                                "isFocused": false,
                                "isUrgent": false,
                                "isOccupied": false
                            });
                    }
                }
            }

            wrapper.buttonsWidth = selectedWidth + (Object.entries(workspaceButtons).length - 1) * (normalWidth + spacing) + spacing;
        }
    }
}
