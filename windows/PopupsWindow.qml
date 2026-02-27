import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets
import qs.modules.tray

PanelWindow {
    id: root

    property bool popupVisible: trayMenuVisibility > 1 || trayContextMenus.length > 0
    property int trayMenuVisibility: 0
    property list<var> trayContextMenus
    property list<var> contextMenus
    property var closeCallbacks: {
        "trayMenu": null,
        "contextPopup": null,
    }

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: root.popupVisible ? full : null
    }

    function closeCurrentPopup() {
        if (closeCallbacks.contextPopup) {
            closeCallbacks.contextPopup();
            closeCallbacks.contextPopup = null;
        } else if (closeCallbacks.trayMenu) {
            closeCallbacks.trayMenu();
            closeCallbacks.trayMenu = null;
        } else
            closePopups();
    }
    function closePopups() {
        trayMenuPopup.hide();
        closeCallbacks.trayMenu = null;
        closeContextPopups();
    }
    function closeContextPopups() {
        for (var i = 0; i < trayContextMenusVariants.instances.length; i++)
            trayContextMenusVariants.instances[i].hide();

        closeCallbacks.contextPopup = null;
    }
    function openTrayMenuAt(item: Item) {
        trayMenuPopup.open(item);

        closeCallbacks.trayMenu = trayMenuPopup.hide
    }
    function openTrayItemPopupAt(item: Item, id: var, menu: var, pinned: bool, submenu = false): var {
        if (!submenu) {
            if (trayContextMenus.some(x => x.id === id))
                // console.log("popup", id, "already opened")
                return;

            closeContextPopups();
        }

        // console.log("creating popup", id)
        trayContextMenus.push({"anchorItem": item, "isSubmenu": submenu, "id": id, "menu": menu, "pinned": pinned, "verticalMargin": submenu ? 0 : pinned ? 10 + 4 : 4, "horizontalMargin": pinned ? 6 - 4 : -4})

        if (!submenu)
            closeCallbacks.contextPopup = trayContextMenusVariants.instances[trayContextMenusVariants.instances.length - 1].hide

        return trayContextMenusVariants.instances[trayContextMenusVariants.instances.length - 1]
    }
    function destroyTrayItemPopup(id: var) {
        var newtrayContextMenus = []
        for (var i = 0; i < trayContextMenus.length; i++)
            if (trayContextMenus[i].id !== id)
                newtrayContextMenus.push(trayContextMenus[i])

        trayContextMenus = newtrayContextMenus;

        if (id === closeCallbacks.contextPopup ?? "")
            closeCallbacks.contextPopup = null
    }

    Variants {
        id: trayContextMenusVariants
        model: root.trayContextMenus

        delegate: TrayItemPopup {
            id: contextPopup

            required property var modelData

            parentWindow: root
            menu: modelData.menu
            popupId: modelData.id
            pinned: modelData.pinned
            isSubmenu: modelData.isSubmenu
            anchorItem: modelData.anchorItem
            verticalMargin: modelData.verticalMargin
            horizontalMargin: modelData.horizontalMargin

            onHidden: {
                root.destroyTrayItemPopup(contextPopup.popupId)
            }
            onTriggered: {
                // root.closeContextPopups()
                root.closePopups()
            }
        }
    }

    MouseArea {
        id: full
        enabled: root.popupVisible

        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: {
            root.closeCurrentPopup();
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
