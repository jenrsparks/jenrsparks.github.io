(function () {
    function hexToRgbString(rawValue) {
        console.log("Raw value: ${rawValue}")
        const cleaned = String(rawValue || "").trim().replace(/^#/, "");
        const hex6 = /^[0-9a-fA-F]{3}$/.test(cleaned)
            ? cleaned.split("").map((ch) => ch + ch).join("")
            : cleaned;

        if (!/^[0-9a-fA-F]{6}$/.test(hex6)) {
            return null;
        }

        const r = parseInt(hex6.slice(0, 2), 16);
        const g = parseInt(hex6.slice(2, 4), 16);
        const b = parseInt(hex6.slice(4, 6), 16);
        console.log(`returned value: RGB ${r}, ${g}, ${b}`);
        return `RGB ${r}, ${g}, ${b}`;
    }

    function populatePantoneRgb() {
        const cards = document.querySelectorAll(".paint-card");
        if (!cards.length) {
            console.warn("No cards found");
            return;
        } else {
            console.log(`Found ${cards.length} cards.`);
        }

        cards.forEach((card) => {
            const rgbEl = card.querySelector(".paint-rgb");
            if (!rgbEl) {
                console.warn("bailing for not finding the element");
                return;
            }

            const hexSpan = card.querySelector(".paint-hex");
            const sourceHex =
                card.dataset.hex ||
                (hexSpan ? hexSpan.textContent : "") ||
                card.style.getPropertyValue("--swatch");

            const formatted = hexToRgbString(sourceHex);
            if (!formatted) {
                console.error("Invalid hex value on .paint-card:", sourceHex, card);
                return;
            }

            console.log(`Output: ${formatted}`);
            rgbEl.textContent = formatted;
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", populatePantoneRgb);
        console.log("not yet ready");
    } else {
        console.log("Ready and running");
        populatePantoneRgb();
        console.log("Done!");
    }
})();
