(function () {
    function activateTab(tab, tabs) {
        const container = tab.closest("[data-tabs]");
        tabs.forEach((t) => {
            const selected = t === tab;
            t.setAttribute("aria-selected", String(selected));
            t.tabIndex = selected ? 0 : -1;
            const panelId = t.getAttribute("aria-controls");
            const panel = panelId ? document.getElementById(panelId) : null;
            if (panel) {
                panel.hidden = !selected;
            }
            window.dispatchEvent(new Event('resize'));
        });

        if (container) {
            container.dispatchEvent(
                new CustomEvent("tg:tabchange", {
                    bubbles: true,
                    detail: { activeTabId: tab.id, panelId: tab.getAttribute("aria-controls") },
                })
            );
        }
    }

    document.querySelectorAll("[data-tabs]").forEach((container) => {
        const tabs = Array.from(container.querySelectorAll('[role="tab"]'));
        tabs.forEach((tab, index) => {
            tab.addEventListener("click", () => activateTab(tab, tabs));
            tab.addEventListener("keydown", (e) => {
                let nextIndex = null;
                if (e.key === "ArrowRight") nextIndex = (index + 1) % tabs.length;
                if (e.key === "ArrowLeft") nextIndex = (index - 1 + tabs.length) % tabs.length;
                if (nextIndex !== null) {
                    e.preventDefault();
                    tabs[nextIndex].focus();
                    activateTab(tabs[nextIndex], tabs);
                }
            });
        });
    });
})();
