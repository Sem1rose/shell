import Quickshell
import Quickshell.Io
import Quickshell.Widgets

import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property real rowHeight: 65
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
                iconName: toggled ? "do-not-disturb-on-rounded" : "do-not-disturb-on-outline-rounded"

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
