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

    property bool popupVisible: trayMenuVisibility > 1 || contextMenus.length > 0
    property int trayMenuVisibility: 0
    property list<var> contextMenus
    property var closeCallbacks: {
        "trayMenu": null,
        "trayContextPopup": null,
    }

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top

    color: "transparent"
    implicitWidth: 1920
    implicitHeight: 1080

    mask: Region {
        item: root.popupVisible ? full : null
    }

    function closeCurrentPopup() {
        if (closeCallbacks.trayContextPopup !== null) {
            const index = contextMenusVariants.instances.findIndex(x => x.popupId === closeCallbacks.trayContextPopup);
            if (index > -1){
                const callback = contextMenusVariants.instances[index].hide;
                callback();
                closeCallbacks.trayContextPopup = null;
            }
        } else if (closeCallbacks.trayMenu !== null) {
            const callback = closeCallbacks.trayMenu;
            callback();
            closeCallbacks.trayMenu = null;
        } else {
            closePopups();
        }
    }
    function closePopups() {
        trayMenuPopup.hide();
        closeTrayContextPopups();
    }
    function closeTrayContextPopups() {
        for (var i = 0; i < contextMenusVariants.instances.length; i++)
            contextMenusVariants.instances[i].hide();

        closeCallbacks.trayContextPopup = null;
    }
    function openTrayMenuAt(item: Item) {
        trayMenuPopup.open(item);

        closeCallbacks.trayMenu = trayMenuPopup.hide
    }
    function openTrayItemContextPopupAt(item: Item, id: var, menu: var, pinned: bool) {
        if (contextMenus.some(x => x.id === id)) {
            // console.log("popup", id, "already opened")
            return;
        }

        // console.log("creating popup", id)
        closeTrayContextPopups();

        contextMenus.push({"anchorItem": item, "submenu": false, "id": id, "menu": menu, "topMargin": pinned? 10 + 4 : 4, "rightMargin": 4, "pinned": pinned})

        closeCallbacks.trayContextPopup = id
    }
    function openTrayItemSubmenuAt(item: Item, id: var, menu: var): var {
        contextMenus.push({"anchorItem": item, "submenu": true, "id": id, "menu": menu, "topMargin": 0, "rightMargin": 4, "pinned": false})

        return contextMenusVariants.instances[contextMenusVariants.instances.length - 1]
    }
    function destroyTrayItemContextPopup(id: var) {
        var newContextMenus = []
        for (var i = 0; i < contextMenus.length; i++)
            if (contextMenus[i].id !== id)
                newContextMenus.push(contextMenus[i])

        contextMenus = newContextMenus;

        if (id === closeCallbacks.trayContextPopup ?? "")
            closeCallbacks.trayContextPopup = null
    }

    Variants {
        id: contextMenusVariants
        model: root.contextMenus

        delegate: TrayItemContextPopup {
            id: contextPopup

            required property var modelData

            popupId: modelData.id
            anchorItem: modelData.anchorItem
            menu: modelData.menu
            submenu: modelData.submenu
            topMargin: modelData.topMargin
            rightMargin: modelData.rightMargin
            pinned: modelData.pinned

            onHidden: {
                root.destroyTrayItemContextPopup(contextPopup.popupId)
            }
            onTriggered: {
                // root.closeTrayContextPopups()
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

        anchor.window: root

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
