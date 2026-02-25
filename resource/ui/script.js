//window.addEventListener("load", () => {
//    const ua = navigator.userAgent;
//
//    // Extraire le build correct
//    const match = ua.match(/CitizenFX\/([\d\.]+)/);
//    const buildStr = match ? match[1] : "0";
//    const segments = buildStr.split(".");
//    const build = segments.length === 4 ? parseInt(segments[3], 10) : 0;
//
//    // Déterminer Beta ou Release
//    let channel = build <= 26010 ? "beta" : "release";
//
//    console.log("Detected channel:", channel, "build:", build);
//
//    fetch(`https://${GetParentResourceName()}/clientChannel`, {
//        method: "POST",
//        headers: { "Content-Type": "application/json" },
//        body: JSON.stringify({ channel: channel, build: build })
//    });
//});