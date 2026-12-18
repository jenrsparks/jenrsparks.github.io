(function () {
    function parseRgb(rawValue) {
        const match = String(rawValue || "").trim().match(
            /^rgba?\(\s*(\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)/
        );
        if (!match) {
            return null;
        }

        const channels = match.slice(1, 4).map((channel) =>
            Math.max(0, Math.min(255, Math.round(Number(channel))))
        );
        return channels;
    }

    function rgbToHex([r, g, b]) {
        return `#${[r, g, b]
            .map((channel) => channel.toString(16).padStart(2, "0"))
            .join("")}`.toUpperCase();
    }

    function populatePaintValues() {
        document.querySelectorAll(".paint-card").forEach((card) => {
            const swatch = card.querySelector(".paint-swatch");
            const hexEl = card.querySelector(".paint-hex");
            const rgbEl = card.querySelector(".paint-rgb");
            if (!swatch) {
                return;
            }

            const computedColor = getComputedStyle(swatch).backgroundColor;
            const rgb = parseRgb(computedColor);
            if (!rgb) {
                return;
            }

            const hex = rgbToHex(rgb);
            card.dataset.hex = hex;
            card.dataset.copy = hex;

            if (hexEl) {
                hexEl.textContent = hex;
            }
            if (rgbEl) {
                rgbEl.textContent = `RGB ${rgb[0]}, ${rgb[1]}, ${rgb[2]}`;
            }
        });
    }

    function schedulePopulate() {
        window.requestAnimationFrame(populatePaintValues);
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", schedulePopulate);
    } else {
        schedulePopulate();
    }

    const observer = new MutationObserver(schedulePopulate);
    observer.observe(document.documentElement, {
        attributes: true,
        attributeFilter: ["data-theme"],
    });
})();
