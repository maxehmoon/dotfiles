from pathlib import Path
import shutil
import sys
here = Path(__file__).resolve().parent
build = Path(sys.argv[1])
out = Path(sys.argv[2])
shutil.copytree('/usr/share/plasma/plasmoids/org.kde.latte.plasmoid',out,dirs_exist_ok=True)
ui = out/'contents/ui'
def change(name,old,new):
    file=ui/name
    data=file.read_text()
    if data.count(old) != 1:
        raise SystemExit(f'Unexpected Latte source in {name}. Check the package version.')
    file.write_text(data.replace(old,new))
change('main.qml','import "task" as Task','import "graphite" as Graphite\nimport "task" as Task')
change('main.qml','LatteTasks.PreviewProcess {','Graphite.PreviewProcess {')
for file,model in [('task/TaskItem.qml','model'),('task/SubWindows.qml','kid.model')]:
    change(file, 'appPid: Number('+model+'.AppPid', 'screenNumber: root.isolatedPreview.screenNumber('+model+'.ScreenGeometry, '+model+'.Geometry),\n                    appPid: Number('+model+'.AppPid')
change('task/MinimizedWindowItem.qml', 'appPid: current.appPid', 'screenNumber: taskItem.taskHost.isolatedPreview.screenNumber(current.model.ScreenGeometry, current.model.Geometry),\n            appPid: current.appPid')
plugin = ui/'graphite'
plugin.mkdir(exist_ok=True)
for file in [here/'plugin/qmldir',build/'libgraphite.so',build/'graphite-preview']:
    shutil.copy2(file,plugin/file.name)
