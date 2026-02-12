import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

import QtQuick
import QtQuick.Layouts

import qs.services
import qs.widgets

PanelWindow {
    id: root

    property bool popupVisible: trayMenuVisiblity > 1
    property int trayMenuVisiblity: 0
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
        if (closeCallbacks.trayContextPopup ?? false) {
            const index = contextMenusVariants.instances.findIndex(x => x.popupId === closeCallbacks.trayContextPopup);
            if (index > -1){
                const callback = contextMenusVariants.instances[index].hide;
                callback();
                closeCallbacks.trayContextPopup = null;
            }
        } else if (closeCallbacks.trayMenu ?? false) {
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
    function openTrayItemContextPopupAt(item: Item, id: var, menu: var) {
        if (contextMenus.some(x => x.anchorItem === item)) {
            console.log("popup", id, "already opened")
            return;
        }

        console.log("creating a popup", id)
        closeTrayContextPopups();

        contextMenus.push({"anchorItem": item, "id": id, "menu": menu})

        closeCallbacks.trayContextPopup = id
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

            onHidden: {
                root.destroyTrayItemContextPopup(contextPopup.popupId)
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
            root.trayMenuVisiblity = 0
        }
        onHiding: {
            root.trayMenuVisiblity = 1
        }
        onShowing: {
            root.trayMenuVisiblity = 2
        }
        onShown: {
            root.trayMenuVisiblity = 3
        }
    }
}
