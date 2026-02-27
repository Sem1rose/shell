import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Item {
    id: root

    property real bottomLeftRadius: dndTile._radius
    property real bottomRightRadius: caffeineTile._radius
    property real rowHeight: 70
    property real margins: 10

    implicitWidth: parent.width
    implicitHeight: (rowHeight + margins) * children[0].children.length - margins

    ColumnLayout {
        anchors.fill: parent
        spacing: root.margins

        RowLayout {
            spacing: root.margins

            QsTile {
                id: dndTile

                text: "Do not disturb"
                icon: "do-not-disturb"

                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            QsTile {
                id: caffeineTile

                text: "Caffeine"
                icon: "caffeine"

                Layout.fillWidth: true
                Layout.fillHeight: true

                toggled: Caffeine.inhibiting

                onToggle: state => {
                    if (toggled)
                        Caffeine.overdose("caffein-tile")
                    else
                        Caffeine.goInsane("caffein-tile")
                }

                // onToggle: state => {
                //     toggleProcess.startDetached();
                // }

                // Timer {
                //     interval: 1000
                //     running: true
                //     repeat: true

                //     onTriggered: {
                //         hypridlePollProcess.running = true;
                //     }
                // }
                // Process {
                //     id: hypridlePollProcess
                //     command: ["pidof", "hypridle"]
                //     running: true

                //     onExited: code => {
                //         caffeineTile.toggled = code !== 0;
                //     }
                // }
                // Process {
                //     id: toggleProcess
                //     command: ["sh", "-c", "pkill hypridle || hypridle"]
                // }
            }
        }
    }
}
