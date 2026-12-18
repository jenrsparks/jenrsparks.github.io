(function () {
    function parseRgb(rawValue) {
        const cleaned = String(rawValue || "").trim();
        const hexMatch = cleaned.match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
        if (hexMatch) {
            let hex = hexMatch[1];
            if (hex.length === 3) {
                hex = hex.split("").map((channel) => channel + channel).join("");
            }

            return [
                parseInt(hex.slice(0, 2), 16),
                parseInt(hex.slice(2, 4), 16),
                parseInt(hex.slice(4, 6), 16),
            ];
        }

        const match = cleaned.match(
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

    function relativeLuminance([r, g, b]) {
        const channels = [r, g, b].map((channel) => {
            const value = channel / 255;
            return value <= 0.04045
                ? value / 12.92
                : Math.pow((value + 0.055) / 1.055, 2.4);
        });

        return (
            0.2126 * channels[0] +
            0.7152 * channels[1] +
            0.0722 * channels[2]
        );
    }

    function contrastRatio(first, second) {
        const firstLuminance = relativeLuminance(first);
        const secondLuminance = relativeLuminance(second);
        const lighter = Math.max(firstLuminance, secondLuminance);
        const darker = Math.min(firstLuminance, secondLuminance);
        return (lighter + 0.05) / (darker + 0.05);
    }

    function resolvedTextColor(rgb) {
        const root = document.documentElement;
        const styles = getComputedStyle(root);
        const candidates = [
            styles.getPropertyValue("--tg-text-primary-light"),
            styles.getPropertyValue("--tg-text-primary-dark"),
        ];

        let bestColor = candidates[0];
        let bestRatio = -1;

        candidates.forEach((candidate) => {
            const candidateRgb = parseRgb(candidate);
            if (!candidateRgb) {
                return;
            }

            const ratio = contrastRatio(rgb, candidateRgb);
            if (ratio > bestRatio) {
                bestRatio = ratio;
                bestColor = candidate;
            }
        });

        return bestColor.trim();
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
            swatch.style.setProperty("--swatch-text", resolvedTextColor(rgb));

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
