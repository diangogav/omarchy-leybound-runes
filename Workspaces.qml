import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.diangogav.leybound-runes"

  readonly property color energyStart: tokenColor("energy-start", Color.accent)
  readonly property color energyEnd: tokenColor("energy-end", Color.popups.border)
  readonly property color warning: tokenColor("warning", Color.urgent)

  function tokenColor(name, fallback) {
    var raw = Color.shellValues["leybound-signature." + name]
    return raw ? Color.flatColor(raw, fallback) : fallback
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) if (values[i].id === id) return values[i]
    return null
  }

  function windowCount(id) {
    var workspace = workspaceById(id)
    return workspace === null ? 0 : workspace.toplevels.values.length
  }

  function workspaceIsActive(id) {
    var workspace = workspaceById(id)
    return workspace !== null && (workspace.focused || workspace.toplevels.values.length > 0)
  }

  function workspaceIds() {
    var ids = [1, 2, 3, 4, 5]
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id > 0 && id <= 10 && ids.indexOf(id) === -1) ids.push(id)
    }
    ids.sort(function(left, right) { return left - right })
    return ids
  }

  function focusWorkspace(id) {
    if (!root.bar) return
    root.bar.run("hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ workspace = \"" + id + "\" })"))
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(2)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(2)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceIds()

      WidgetButton {
        id: rune
        required property int index
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property int windows: root.windowCount(modelData)
        readonly property bool occupied: windows > 0
        readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData
        readonly property bool urgent: workspace !== null && workspace.urgent
        readonly property int previousWorkspaceId: index > 0 ? root.workspaceIds()[index - 1] : -1
        readonly property bool connectedToPrevious: index > 0 && (occupied || focused) && root.workspaceIsActive(previousWorkspaceId)

        bar: root.bar
        text: modelData === 10 ? "0" : String(modelData)
        fontSize: Style.font.caption
        foreground: focused ? Color.background : (urgent ? root.warning : (bar ? bar.barForeground : Color.foreground))
        dimmed: !occupied && !focused && !urgent
        horizontalMargin: 0
        verticalPadding: 0
        fixedWidth: root.vertical ? root.barSize : Style.space(27)
        fixedHeight: root.barSize
        tooltipText: "Workspace " + modelData + (focused ? " — focused" : (urgent ? " — urgent" : (occupied ? " — occupied" : " — empty"))) + " · " + windows + (windows === 1 ? " window" : " windows")
        onPressed: function() { root.focusWorkspace(modelData) }

        Rectangle {
          z: -4
          visible: rune.connectedToPrevious
          x: root.vertical ? (rune.width - width) / 2 : -grid.columnSpacing - (rune.width - runeDiamond.width) / 2
          y: root.vertical ? -grid.rowSpacing - (rune.height - runeDiamond.height) / 2 : (rune.height - height) / 2
          width: root.vertical ? Math.max(1, Style.space(1)) : grid.columnSpacing + rune.width - runeDiamond.width
          height: root.vertical ? grid.rowSpacing + rune.height - runeDiamond.height : Math.max(1, Style.space(1))
          radius: Math.min(width, height) / 2
          color: Util.alpha(root.energyEnd, rune.focused ? 0.62 : 0.38)

          Behavior on color { ColorAnimation { duration: 180 } }
        }

        Rectangle {
          z: -3
          visible: rune.focused
          width: runeDiamond.width + Style.space(5)
          height: width
          anchors.centerIn: parent
          rotation: 45
          radius: Style.space(3)
          color: Util.alpha(root.energyStart, 0.07)
          border.width: Math.max(1, Style.space(1))
          border.color: Util.alpha(root.energyStart, 0.34)

          SequentialAnimation on opacity {
            running: rune.focused
            loops: Animation.Infinite
            NumberAnimation { to: 0.48; duration: 1100; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.82; duration: 1450; easing.type: Easing.InOutSine }
          }
        }

        Rectangle {
          id: runeDiamond
          z: -2
          width: Math.min(rune.width, rune.height) - Style.space(8)
          height: width
          anchors.centerIn: parent
          rotation: 45
          radius: Style.space(2)
          color: rune.focused ? "white" : (rune.tooltipHovered ? Util.alpha(root.energyStart, 0.13) : "transparent")
          border.width: rune.focused ? 0 : Math.max(1, Style.space(1))
          border.color: rune.urgent ? root.warning : (rune.occupied ? Util.alpha(root.energyStart, 0.72) : Util.alpha(rune.foreground, 0.24))
          gradient: rune.focused ? focusedGradient : null

          Gradient {
            id: focusedGradient
            GradientStop { position: 0.0; color: root.energyStart }
            GradientStop { position: 1.0; color: root.energyEnd }
          }

          Behavior on color { ColorAnimation { duration: 160 } }
          Behavior on border.color { ColorAnimation { duration: 160 } }
        }

        Rectangle {
          visible: rune.occupied && !rune.focused
          width: rune.urgent ? Style.space(7) : Style.space(4)
          height: rune.urgent ? Style.space(2) : width
          radius: height / 2
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.bottom: parent.bottom
          anchors.bottomMargin: Style.space(2)
          color: rune.urgent ? root.warning : root.energyEnd
        }

        Rectangle {
          id: urgentBadge
          visible: rune.urgent
          width: Style.space(8)
          height: width
          radius: width / 2
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.rightMargin: Style.space(1)
          anchors.topMargin: Style.space(1)
          color: root.warning

          Text {
            anchors.centerIn: parent
            text: "!"
            color: Color.background
            font.family: rune.fontFamily
            font.pixelSize: Style.font.caption * 0.72
            font.bold: true
          }

          SequentialAnimation on opacity {
            running: rune.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.38; duration: 430; easing.type: Easing.OutSine }
            NumberAnimation { to: 0.92; duration: 760; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.62; duration: 520; easing.type: Easing.InSine }
            NumberAnimation { to: 1; duration: 680; easing.type: Easing.OutSine }
          }

          SequentialAnimation on scale {
            running: rune.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 1.22; duration: 480; easing.type: Easing.OutCubic }
            NumberAnimation { to: 0.92; duration: 820; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.08; duration: 570; easing.type: Easing.OutSine }
            NumberAnimation { to: 1; duration: 520; easing.type: Easing.InOutSine }
          }
        }
      }
    }
  }
}
