pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property list<var> inhibitors: []
    property bool inhibiting: false

    function overdose(name: var) {
        if (inhibitors.includes(name)) {
            console.log("inhibitor", name, "already registered");
            return;
        }

        inhibitors.push(name);
        if (inhibitors.length > 0 && !inhibiting)
            _startInhibitor();
    }
    function goInsane(name: var) {
        if (!inhibitors.includes(name)) {
            console.log("inhibitor", name, "not registered");
            return;
        }

        inhibitors.splice(inhibitors.indexOf(name), 1);
        if (inhibitors.length > 0 && !inhibiting)
            _startInhibitor();
        else if (inhibitors.length == 0) {
            inhibitionService.running = false;
            inhibiting = false;
        }
    }

    function _startInhibitor() {
        inhibitionService.command = ["systemd-inhibit", "--what=idle", "--why=Idle inhibition", "--mode=block", "sleep", "infinity"];
        inhibitionService.running = true;
        inhibiting = true;
    }

    Process {
        id: inhibitionService

        onExited: (code, status) => {
            root.inhibiting = false;
            root.inhibitors = [];
        }
    }
}
