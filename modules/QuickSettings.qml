import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

Item {
    id: root

    property real bottomLeftRadius: dndTile.bottomLeftRadius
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

            NotificationVerbosity {
                id: dndTile

                Layout.fillHeight: true
            }
            QsTile {
                id: caffeineTile

                text: "Caffeine"
                icon: "caffeine"
                toggled: Caffeine.inhibiting

                Layout.fillHeight: true

                onToggle: state => {
                    if (state)
                        Caffeine.overdose("caffein-tile")
                    else
                        Caffeine.goInsane("caffein-tile")
                }
            }
        }
        // RowLayout {
        //     spacing: root.margins

        //     QsTile {
        //         id: hidePillTile

        //         halfTile: true

        //         Layout.fillHeight: true
        //     }

        //     QsTile {
        //         halfTile: true

        //         Layout.fillHeight: true
        //     }
        // }
    }
}
