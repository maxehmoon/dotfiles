import QtQuick
import QtQuick.Layouts
import QtQml
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    Plasmoid.status: PlasmaCore.Types.HiddenStatus

    // Follow the panel's visual children so newly created menus and tray items
    // inherit the same styling. No polling or input handlers.
    function collect(item, widget, list, metric) {
        if (!item || item === root) return
        if (item instanceof PlasmoidItem)
            widget = item.plasmoid?.pluginName ?? ""
        if (widget === "org.kde.plasma.kvitals" && item instanceof Loader && "itemData" in item)
            metric = item
        if (metric && item instanceof Kirigami.Icon)
            list.push({node: item, metric: metric})
        if (item.itemId === "org.kde.plasma.volume" && item.applet?.compactRepresentationItem) {
            for (const icon of item.applet.compactRepresentationItem.children)
                if (icon instanceof Kirigami.Icon) list.push({node: icon, audio: item.applet.plasmoid})
        }
        if (item.itemId === "Granola_status_icon_1" && item.iconContainer) {
            for (const icon of item.iconContainer.children)
                if (icon instanceof Kirigami.Icon) list.push({node: icon, tray: true})
        }
        for (const child of item.children) collect(child, widget, list, metric)
    }

    Instantiator {
        model: {
            const list = []
            let panel = root.parent
            while (panel && !(panel instanceof ContainmentItem)) panel = panel.parent
            if (panel) root.collect(panel, "", list, null)
            return list
        }
        delegate: QtObject {
            id: entry
            required property var modelData
            readonly property bool tray: modelData.tray === true
            readonly property string symbol: {
                const data = modelData.metric?.itemData
                if (!data || data.segments) return ""
                return ({"ram/percentage": "memory", "cpu/usage": "processor",
                         "net/down": "down", "net/up": "up"})[data.id] ?? ""
            }
            // Keep each compact reading next to its icon when the digit count drops.
            readonly property var reading: {
                const row = modelData.metric?.item
                if (!symbol || !(row instanceof RowLayout)) return null
                for (const label of row.children)
                    if (label instanceof Text && label.horizontalAlignment === Text.AlignRight)
                        return label
                return null
            }
            // KVitals also pads the strings themselves, independently of the layout.
            property Binding readingText: Binding {
                when: Plasmoid.configuration.applyStyle && entry.reading !== null
                target: entry.reading
                property: "text"
                value: String(entry.modelData.metric?.itemData?.value ?? "").trim()
            }
            property Binding readingWidth: Binding {
                when: Plasmoid.configuration.applyStyle && entry.reading !== null
                target: entry.reading ? entry.reading.Layout : null
                property: "preferredWidth"
                value: -1
            }
            property Binding digits: Binding {
                when: Plasmoid.configuration.applyStyle && entry.reading !== null
                target: entry.reading
                property: "font.features"
                value: ({"tnum": 1})
            }
            property Binding style: Binding {
                when: Plasmoid.configuration.applyStyle && entry.tray
                target: entry.modelData.node
                property: "isMask"
                value: true
            }
            // Keep the 18 px artwork on its pixel grid instead of rounding it to 16 px.
            property Binding metricSize: Binding {
                when: Plasmoid.configuration.applyStyle && entry.symbol !== ""
                target: entry.symbol ? entry.modelData.node : null
                property: "roundToIconSize"
                value: false
            }
            // Leave amplified-volume warnings and unknown states to Plasma.
            readonly property string artwork: {
                if (symbol) return "topbar-kv-" + symbol
                const state = /^audio-volume-(low|medium|high|muted)-symbolic$/.exec(modelData.audio?.icon ?? "")
                return state ? "topbar-speaker-" + state[1] : ""
            }
            property Binding artworkSource: Binding {
                when: Plasmoid.configuration.applyStyle && entry.artwork !== ""
                target: entry.tray ? null : entry.modelData.node
                property: "source"
                value: entry.artwork ? Qt.resolvedUrl("../icons/" + entry.artwork + ".svg") : ""
            }
            property Binding colour: Binding {
                when: Plasmoid.configuration.applyStyle && entry.tray
                target: entry.modelData.node
                property: "color"
                value: Kirigami.Theme.textColor
            }
        }
    }
}
