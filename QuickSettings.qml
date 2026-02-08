import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Item {
    id: root

    property real rowHeight: 70
    property real margins: 10

    anchors.bottom: parent.bottom
    implicitWidth: parent.width
    implicitHeight: (rowHeight + root.margins) * children[0].children.length - root.margins

    ColumnLayout {
        anchors.fill: parent
        spacing: root.margins

        RowLayout {
            spacing: root.margins

            QsTile {
                text: "Do not disturb"
                iconName: "do-not-disturb-on-rounded"

                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            QsTile {
                id: caffeineTile

                text: "Caffeine"
                iconName: "coffee-rounded"

                Layout.fillWidth: true
                Layout.fillHeight: true

                onToggle: state => {
                    toggleProcess.startDetached();
                }

                Timer {
                    interval: 1000
                    running: true
                    repeat: true

                    onTriggered: {
                        hypridlePollProcess.running = true;
                    }
                }
                Process {
                    id: hypridlePollProcess
                    command: ["pidof", "hypridle"]
                    running: true

                    onExited: code => {
                        caffeineTile.toggled = code !== 0;
                    }
                }
                Process {
                    id: toggleProcess
                    command: ["sh", "-c", "pkill hypridle || hypridle"]
                }
            }
        }
    }
}
