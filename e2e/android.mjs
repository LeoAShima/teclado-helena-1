// Opens the client in Chrome on a connected Android device and taps its keys.
// Usage: node android.mjs URL KEY...
import { execFileSync } from "node:child_process";
import { writeFileSync } from "node:fs";

const [url, ...keys] = process.argv.slice(2);
const adb = (...args) => execFileSync("adb", args, { maxBuffer: 1e8 });
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const PORT = 9222;

async function retry(what, action, seconds = 90) {
    const end = Date.now() + seconds * 1000;
    for (;;) {
        try {
            return await action();
        } catch (error) {
            if (Date.now() > end) throw new Error(`${what}: ${error.message}`);
            await sleep(1000);
        }
    }
}

async function openPage() {
    adb("shell", "settings put secure immersive_mode_confirmations confirmed");
    adb("shell", "am set-debug-app --persistent com.android.chrome");
    adb("shell", "echo 'chrome --disable-fre --no-first-run --no-default-browser-check' > /data/local/tmp/chrome-command-line");
    adb("shell", "pm grant com.android.chrome android.permission.POST_NOTIFICATIONS");
    adb("shell", "am force-stop com.android.chrome");
    adb("shell", `am start -n com.android.chrome/com.google.android.apps.chrome.Main -a android.intent.action.VIEW -d ${url}`);
    adb("forward", `tcp:${PORT}`, "localabstract:chrome_devtools_remote");
    const page = await retry("page", async () => {
        const pages = await (await fetch(`http://127.0.0.1:${PORT}/json`)).json();
        const found = pages.find((page) => page.url.startsWith(url));
        if (!found) throw new Error(JSON.stringify(pages.map((page) => page.url)));
        return found;
    });
    const socket = new WebSocket(page.webSocketDebuggerUrl);
    await new Promise((resolve, reject) => {
        socket.onopen = resolve;
        socket.onerror = () => reject(new Error("devtools"));
    });
    let id = 0;
    return (expression) =>
        new Promise((resolve, reject) => {
            const request = ++id;
            const timer = setTimeout(() => reject(new Error("evaluate timed out")), 10000);
            socket.addEventListener("message", function listener({ data }) {
                const message = JSON.parse(data);
                if (message.id !== request) return;
                clearTimeout(timer);
                socket.removeEventListener("message", listener);
                resolve(message.result?.result?.value);
            });
            socket.send(JSON.stringify({ id: request, method: "Runtime.evaluate", params: { expression, returnByValue: true } }));
        });
}

// Finds where the page is on the screen, with a tap the client does not see.
async function calibrate(evaluate) {
    await evaluate(`window.__tap = null; for (const type of ["pointerdown", "pointerup"])
        window.addEventListener(type, (e) => { if (type == "pointerdown") window.__tap = [e.clientX, e.clientY];
            e.stopImmediatePropagation(); }, { capture: true, once: true })`);
    const [width, height] = adb("shell", "wm size").toString().match(/(\d+)x(\d+)/).slice(1).map(Number).sort((a, b) => b - a);
    const [x, y] = [width >> 1, height >> 1];
    adb("shell", `input tap ${x} ${y}`);
    const [tapX, tapY] = await retry("calibration", async () => {
        const tap = await evaluate("window.__tap");
        if (!tap) throw new Error("no tap");
        return tap;
    }, 10);
    const ratio = await evaluate("devicePixelRatio");
    return (cssX, cssY) => [Math.round(x + (cssX - tapX) * ratio), Math.round(y + (cssY - tapY) * ratio)];
}

const evaluate = await openPage();
try {
    await retry("client ready", async () => {
        if (!(await evaluate("document.readyState == 'complete' && !!document.querySelector('[data-key=a]')"))) throw new Error("loading");
    });
    await sleep(5000);
    let toScreen = await calibrate(evaluate);
    for (const [index, key] of keys.entries()) {
        const [x, y] = await evaluate(`(() => { const r = document.querySelector('[data-key="${key}"]').getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; })()`);
        adb("shell", `input tap ${toScreen(x, y).join(" ")}`);
        await sleep(300);
        if (index === 0) {
            // The first tap puts the client in full screen, which moves it.
            await sleep(3000);
            toScreen = await calibrate(evaluate);
        }
    }
    await sleep(1000);
} finally {
    writeFileSync("android.png", adb("exec-out", "screencap", "-p"));
}
process.exit(0);
