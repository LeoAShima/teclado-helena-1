// Sends keys straight to the server, as the client does. Usage: node protocol.mjs HOST KEY...
const [host, ...keys] = process.argv.slice(2);
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const socket = new WebSocket(`ws://${host}:8080/websocket`);
const send = (key, state) => socket.send(JSON.stringify({ action: "KeyPress", data: { key, state } }));
socket.onerror = () => { console.error("connection failed"); process.exit(1); };
socket.onopen = async () => {
    await sleep(1000);
    let shift = false;
    for (const key of keys) {
        send(key, "press");
        if (key === "shift") { shift = true; continue; }
        send(key, "release");
        if (shift) { send("shift", "release"); shift = false; }
        await sleep(100);
    }
    await sleep(1000);
    process.exit(0);
};
