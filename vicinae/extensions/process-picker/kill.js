const { createElement: h, useState } = require("react");
const { Action, ActionPanel, List, Icon, showToast, Toast, closeMainWindow } = require("@vicinae/api");
const { execFileSync } = require("node:child_process");
const { readFileSync } = require("node:fs");

// Field 22 is the start time. The parenthesised process name can itself contain spaces and brackets.
function startTime(pid) {
  const stat = readFileSync(`/proc/${pid}/stat`, "utf8");
  return stat.slice(stat.lastIndexOf(")") + 2).split(" ")[19];
}

function snapshot() {
  const output = execFileSync("/usr/bin/ps", ["-e", "-o", "pid=,user:32=,rss=,comm=", "--sort=-rss"], { encoding: "utf8" });
  const rows = [];
  for (const line of output.trim().split("\n")) {
    const [, id, user, rss, name] = line.trim().match(/^(\d+)\s+(\S+)\s+(\d+)\s+(.+)$/) || [];
    if (!id) continue;
    const pid = Number(id);
    try {
      rows.push({ pid, user, name, memory: Math.round(rss / 1024), started: startTime(pid) });
    } catch (error) {
      if (error.code !== "ENOENT") throw error;
    }
  }
  return rows;
}

async function terminate(row) {
  try {
    if (row.pid <= 1 || row.pid === process.pid) throw new Error("Protected process");
    if (startTime(row.pid) !== row.started) throw new Error("The process has changed");
    process.kill(row.pid, "SIGTERM");
  } catch (error) {
    const message = error.code === "EPERM" ? "Permission denied" :
      ["ENOENT", "ESRCH"].includes(error.code) ? "Process already exited" : error.message;
    return showToast({ style: Toast.Style.Failure, title: message, message: row.name + " · PID " + row.pid });
  }
  await closeMainWindow();
}

exports.default = function KillProcess() {
  // Keep the order stable while the user chooses a target.
  const [rows] = useState(snapshot);
  return h(List, { filtering: true, searchBarPlaceholder: "Search by process name, PID or owner…" },
    h(List.Section, { title: rows.length + " processes" }, rows.map(row =>
      h(List.Item, {
        key: row.pid, id: String(row.pid), title: row.name, icon: Icon.Gear,
        subtitle: "PID " + row.pid + "  ·  " + row.user,
        keywords: [String(row.pid), row.user],
        accessories: [{ text: row.memory + " MB" }],
        actions: h(ActionPanel, null, h(Action, {
          title: "Terminate Process", icon: Icon.XmarkCircle, style: Action.Style.Destructive,
          onAction: () => terminate(row)
        }))
      })
    ))
  );
};
