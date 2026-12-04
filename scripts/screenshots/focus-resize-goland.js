for (const w of workspace.windowList()) {
    if (w.resourceClass.toLowerCase().includes("goland") && w.normalWindow) {
        w.setMaximize(false, false);
        w.frameGeometry = { x: w.frameGeometry.x, y: w.frameGeometry.y, width: 1280, height: 800 };
        workspace.activeWindow = w;
    }
}
