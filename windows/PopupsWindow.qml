import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules
import qs.modules.tray

PanelWindow {
    id: root

    property int trayMenuVisibility: 0
    property int numOpenPopups: 0
    property bool popupsVisible: trayMenuVisibility > 1 || numOpenPopups > 0

    property list<var> openTrayMenusIds

    property var closeCallbacks: ({
        "trayMenu": null,
        "contextPopup": null,
    })

    signal hideContextPopups();

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: root.popupsVisible ? full : null
    }
    MouseArea {
        id: full
        enabled: root.popupsVisible

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: {
            root._closeCurrentPopup();
        }
    }

    function _closeCurrentPopup() {
        if (closeCallbacks.contextPopup) {
            closeCallbacks.contextPopup();
            closeCallbacks.contextPopup = null;
        } else if (closeCallbacks.trayMenu) {
            closeCallbacks.trayMenu();
            closeCallbacks.trayMenu = null;
        } else
            _closePopups();
    }
    function _closePopups() {
        trayMenuPopup.hide();
        closeCallbacks.trayMenu = null;
        _closeContextPopups();
    }
    function _closeContextPopups() {
        hideContextPopups();
        closeCallbacks.contextPopup = null;
    }

    function openTrayMenuAt(item: Item) {
        trayMenuPopup.open(item);
        closeCallbacks.trayMenu = trayMenuPopup.hide
    }
    function openTrayItemPopupAt(item: Item, id: var, menu: var, pinned: bool, submenu = false): var {
        if (openTrayMenusIds.some(x => x === id))
            return;

        if (!submenu)
            _closeContextPopups();

        var popup = trayContextMenuComponent.createObject(root, {
            "parentWindow": root,
            "popupId": id,
            "menu": menu,
            "pinned": pinned,
            "anchorItem": item,
            "isSubmenu": submenu,
            "horizontalMargin": pinned ? 6 - 4 : -4,
            "verticalMargin": submenu ? 0 : pinned ? 10 + 4 : 4,
        })
        root.openTrayMenusIds.push(id)

        if (!submenu)
            closeCallbacks.contextPopup = popup.hide

        root.numOpenPopups++;
        return popup
    }
    function openDropdownPopupAt(item: Item, menu: var, selectedIndex: int, callback: var, openOnSelected: bool, background: var): var {
        _closeContextPopups();

        var popup = dropdownPopupComponent.createObject(root, {
            "menu": menu,
            "anchorItem": item,
            "callback": callback,
            "parentWindow": root,
            "_selectedIndex": selectedIndex,
            "openOnSelected": openOnSelected,
        })
        if (background)
            popup.background = background;

        closeCallbacks.contextPopup = popup.hide

        root.numOpenPopups++;
        return popup
    }

    Component {
        id: trayContextMenuComponent

        TrayItemPopup {
            id: contextPopup

            Connections {
                target: root

                function onHideContextPopups() {
                    hide();
                }
            }

            onHidden: {
                destroy()
            }
            onHiding: {
                const index = root.openTrayMenusIds.indexOf(popupId);
                if (index !== -1)
                  root.openTrayMenusIds.splice(index, 1);

                root.numOpenPopups = Math.max(root.numOpenPopups - 1, 0);
            }
            onTriggered: {
                root._closePopups()
            }
        }
    }

    Component {
        id: dropdownPopupComponent

        DropdownPopup {
            id: dropdownPopup

            Connections {
                target: root

                function onHideContextPopups() {
                    hide();
                }
            }

            onHidden: {
                destroy();
            }
            onHiding: {
                root.numOpenPopups = Math.max(root.numOpenPopups - 1, 0);
            }
            onTriggered: {
                root._closeCurrentPopup()
            }
        }
    }

    TrayMenuPopup {
        id: trayMenuPopup

        parentWindow: root

        onHidden: {
            root.trayMenuVisibility = canOpen? 0 : -1
        }
        onHiding: {
            root.trayMenuVisibility = 1
        }
        onShowing: {
            root.trayMenuVisibility = 2
        }
        onShown: {
            root.trayMenuVisibility = 3
        }
        onCanOpenChanged: {
            if (canOpen)
                root.trayMenuVisibility = 0
            else
                root.trayMenuVisibility = -1
        }
    }
}
