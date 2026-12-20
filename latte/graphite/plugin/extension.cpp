// SPDX-License-Identifier: GPL-2.0-or-later
#include "previewprocess.h"
#include <QQmlExtensionPlugin>
#include <QtQml/qqml.h>

class GraphitePlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)
public:
    void registerTypes(const char *uri) override
    {
        qmlRegisterType<Graphite::PreviewProcess>(uri, 1, 0, "PreviewProcess");
    }
};
#include "extension.moc"
