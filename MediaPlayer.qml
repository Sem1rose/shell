import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import QtQuick

Item {
    id: root

    implicitWidth: parent.width
    implicitHeight: mainContainer.implicitHeight

    property bool hasPlayers: mainContainer.children.length > 1

    // Component {
    //     id: delegate

    //     Row {
    //         id: container
    //         required property var modelData
    //         Text {
    //             text: container.modelData.trackTitle
    //         }
    //         Text {
    //             text: container.modelData.identity
    //         }
    //     }
    // }

    // Column {
    //     id: ass
    // }

    Column {
        id: mainContainer

        Repeater {
            model: Mpris.players

            // mainContainer.Layout.fillWidth: true
            MediaControls {
                // implicitHeight: root.implicitHeight
                implicitWidth: root.implicitWidth
            }
        }
    }
}
