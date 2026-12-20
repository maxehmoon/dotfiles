// Optional Plasma desktop script. Run once on a desktop without a top panel.
(function () {
    if (panels().some(function (p) { return p.location === "top" }))
        throw new Error("A top panel already exists. See kde/README.md to style it manually.")

    const panel = new Panel
    panel.location = "top"
    panel.height = 30
    panel.floating = false

    function add(type, group, settings) {
        const widget = panel.addWidget(type)
        if (!widget) throw new Error("Missing Plasma widget " + type)
        if (settings) {
            widget.currentConfigGroup = [group]
            Object.keys(settings).forEach(function (key) {
                widget.writeConfig(key, settings[key])
            })
            widget.reloadConfig()
        }
    }
    add("org.kde.panel.transparency.toggle", "General", {hideInEditModeEnabled: true})
    add("org.kde.plasma.windowtitlereborn", "Appearance", {
        activityIcon: false, altTxt: "CachyOS", customSize: 18, fontSize: 14,
        isBold: true, lastSpace: 5, midSpace: 3, txt: "%a"
    })
    add("org.kde.plasma.appmenu")
    add("org.kde.plasma.panelspacer")
    add("org.kde.plasma.digitalclock", "Appearance", {
        autoFontAndSize: false, boldText: false, dateDisplayFormat: "BesideTime",
        dateFormat: "longDate", fontFamily: "Inter", fontSize: 9,
        fontStyleName: "Medium", fontWeight: 500, showSeconds: "Always"
    })
    add("org.kde.plasma.panelspacer")
    add("org.kde.plasma.panelspacer", "General", {expanding: false, length: 14})
    add("org.kde.plasma.kvitals", "General", {
        fontFamily: "Inter Medium", fontSize: 13, iconSize: 18, mergeFamilyMetrics: false,
        pinnedMetrics: "cpu/usage,ram/percentage,net/down,net/up", showSeparators: false
    })
    add("org.kde.plasma.systemtray")
    add("local.topbar.icons")
})()
