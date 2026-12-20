/* SPDX-FileCopyrightText: 2026 Latte Dock Contributors
 * SPDX-License-Identifier: GPL-2.0-or-later */
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Effects
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.private.mpris as Mpris

Item {
    id: root
    property var windows: []
    property int edge: PlasmaCore.Types.BottomEdge
    readonly property color popupTextColor: "#f7f7fa"
    readonly property var first: windows[0] ?? ({})
    readonly property string appName: String(first.appName || first.title || "")
    readonly property string channel: /\s+\(nightly\)$/i.test(appName) ? "Nightly" : ""
    readonly property bool vertical: edge === PlasmaCore.Types.LeftEdge || edge === PlasmaCore.Types.RightEdge
    readonly property int cardWidth: 300
    readonly property int cardHeight: 198
    readonly property int count: Math.max(1, windows.length)
    readonly property var playerData: windows.length > 0
        ? mpris2Source.playerForLauncherUrl(String(first.launcherUrl || ""), Number(first.appPid || 0))
        : null
    readonly property bool hasPlayer: playerData !== null && playerData.canControl
    readonly property int mediaHeight: hasPlayer ? 46 : 0

    signal activate(string uuid)
    signal closeRequested(string uuid)
    width: 22 + (vertical ? cardWidth : Math.min(count * (cardWidth + 8) - 8, Screen.width - 38))
    height: 58 + mediaHeight + (vertical ? Math.min(count * (cardHeight + 8) - 8,
                                                   Screen.height - 74 - mediaHeight) : cardHeight)

    Mpris.Mpris2Model { id: mpris2Source }

    component Caption: Text {
        font.family: "Inter"
        font.pixelSize: 13
        color: root.popupTextColor
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        anchors.fill: parent
        radius: 22
        border.color: "#5260636e"
        gradient: Gradient {
            GradientStop { position: 0; color: "#2a2b31" }
            GradientStop { position: 1; color: "#1e1f24" }
        }
    }
    RowLayout {
        x: 16
        width: root.width - 36
        height: 47
        spacing: 7
        Kirigami.Icon {
            Layout.preferredWidth: 25
            Layout.preferredHeight: 25
            source: String(root.first.iconName || "application-x-executable")
            fallback: "application-x-executable"
        }
        Caption {
            font.pixelSize: 14
            font.weight: Font.DemiBold
            text: root.appName.replace(/\s+\(nightly\)$/i, "")
            Layout.maximumWidth: root.width - 160 - channelLabel.implicitWidth
        }
        Caption {
            id: channelLabel
            visible: !!text
            font.pixelSize: 12
            text: root.channel
            color: "#babac3"
        }
        Item { Layout.fillWidth: true }
        Caption {
            font.pixelSize: 12
            text: root.windows.length === 1 ? qsTr("1 window") : qsTr("%1 windows").arg(root.windows.length)
            color: "#bcbcc5"
        }
    }
    ListView {
        x: 11
        y: 47
        width: root.width - 22
        height: root.height - 58 - root.mediaHeight
        model: root.windows
        orientation: root.vertical ? ListView.Vertical : ListView.Horizontal
        spacing: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            id: card
            required property var modelData
            readonly property string uuid: String(modelData.uuid)
            readonly property bool labelled: Number(modelData.screenNumber) > 0
            width: root.cardWidth
            height: root.cardHeight
            radius: 14
            color: hover.hovered ? "#10ffffff" : "transparent"
            border.color: hover.hovered ? "#24ffffff" : "transparent"
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            MouseArea {
                anchors.fill: parent
                onClicked: root.activate(card.uuid)
            }
            Rectangle {
                id: thumbnail
                x: 6; y: 6
                width: card.width - 12
                height: 141
                radius: 9
                color: "#101115"
                layer.enabled: capture.captureReady
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: mask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 0.5
                }
                Loader {
                    id: capture
                    anchors.fill: parent
                    active: card.uuid.length > 0
                    asynchronous: true
                    readonly property bool captureReady: (item as Capture)?.ready ?? false
                    sourceComponent: Capture { uuid: card.uuid }
                }
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 52
                    height: width
                    visible: !capture.captureReady
                    source: String(card.modelData.iconName || "application-x-executable")
                    fallback: "application-x-executable"
                }
            }
            Rectangle {
                id: mask
                anchors.fill: thumbnail
                radius: thumbnail.radius
                visible: false
                layer.enabled: true
            }
            Rectangle {
                anchors.fill: thumbnail
                radius: thumbnail.radius
                color: "transparent"
                border.color: "#17ffffff"
            }
            Caption {
                x: 12; y: card.labelled ? 154 : 160
                height: 18
                width: card.width - 24
                font.weight: Font.Medium
                text: root.windowTitle(card.modelData)
            }
            Row {
                visible: card.labelled
                x: 12; y: 175
                spacing: 5
                Item {
                    width: 14; height: 15
                    Rectangle {
                        x: 0; y: 1; width: 14; height: 10; radius: 2
                        color: "transparent"; border.color: "#b1b2bc"
                    }
                    Rectangle { x: 6; y: 11; width: 2; height: 2; color: "#b1b2bc" }
                    Rectangle { x: 4; y: 13; width: 6; height: 1; color: "#b1b2bc" }
                }
                Caption {
                    height: 15
                    font.pixelSize: 12
                    color: "#b1b2bc"
                    text: qsTr("Screen %1").arg(card.modelData.screenNumber)
                }
            }
            Rectangle {
                x: card.width - width - 13; y: 13
                width: 23; height: 23; radius: 12
                visible: hover.hovered
                color: closeButton.containsMouse ? "#bc4149" : "#ed282931"
                border.color: "#3dffffff"
                Repeater {
                    model: [45, -45]
                    Rectangle {
                        required property int modelData
                        anchors.centerIn: parent
                        width: 11; height: 1.4; radius: 1
                        rotation: modelData
                        color: "white"; antialiasing: true
                    }
                }
                MouseArea {
                    id: closeButton
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested(card.uuid)
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Close window")
                }
            }
        }
    }
    RowLayout {
        x: 20
        y: root.height - root.mediaHeight - 6
        width: root.width - 40
        height: root.mediaHeight
        visible: root.hasPlayer
        enabled: root.playerData?.canControl ?? false

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            PlasmaComponents.Label {
                Layout.fillWidth: true
                maximumLineCount: 1
                elide: Text.ElideRight
                text: root.playerData?.track ?? ""
                color: root.popupTextColor
                textFormat: Text.PlainText
            }

            PlasmaExtras.DescriptiveLabel {
                Layout.fillWidth: true
                maximumLineCount: 1
                elide: Text.ElideRight
                text: root.playerData?.artist ?? ""
                color: root.popupTextColor
                visible: text.length > 0
                textFormat: Text.PlainText
            }
        }

        PlasmaComponents.ToolButton {
            enabled: root.playerData?.canGoPrevious ?? false
            icon.name: mirrored ? "media-skip-forward" : "media-skip-backward"
            icon.color: root.popupTextColor
            onClicked: root.playerData.Previous()
        }

        PlasmaComponents.ToolButton {
            readonly property bool playing: root.playerData?.playbackStatus === Mpris.PlaybackStatus.Playing
            enabled: (playing ? root.playerData?.canPause : root.playerData?.canPlay) ?? false
            icon.name: playing ? "media-playback-pause" : "media-playback-start"
            icon.color: root.popupTextColor
            onClicked: playing ? root.playerData.Pause() : root.playerData.Play()
        }

        PlasmaComponents.ToolButton {
            enabled: root.playerData?.canGoNext ?? false
            icon.name: mirrored ? "media-skip-backward" : "media-skip-forward"
            icon.color: root.popupTextColor
            onClicked: root.playerData.Next()
        }
    }

    function windowTitle(data) {
        const title = String(data.title || data.appName || "")
        const suffix = title.match(/\s+[—–-]\s+([^—–-]+)$/)
        if (suffix && (suffix[1] === data.appName || (root.channel && suffix[1] + " (nightly)" === root.appName)))
            return title.slice(0, suffix.index)
        return title
    }
}
