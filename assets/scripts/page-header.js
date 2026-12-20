(function () {
    "use strict";

    const compactClass = "is-compact";
    let expandedHeight = null;
    let transitionEndTimer = null;

    function updateAnchorOffset(header) {
        document.documentElement.style.setProperty(
            "--tg-page-header-offset",
            `${Math.ceil(header.getBoundingClientRect().height)}px`
        );
    }

    function updateReservedSpace(header, reservedSpace) {
        if (expandedHeight === null) {
            expandedHeight = header.getBoundingClientRect().height;
        }

        const compactedHeight = header.getBoundingClientRect().height;
        reservedSpace.style.height = `${Math.max(0, expandedHeight - compactedHeight)}px`;
    }

    function setCompactState(header, reservedSpace, compact) {
        if (header.classList.contains(compactClass) === compact) {
            return;
        }

        header.classList.toggle(compactClass, compact);
        updateReservedSpace(header, reservedSpace);
        updateAnchorOffset(header);

        window.clearTimeout(transitionEndTimer);
        transitionEndTimer = window.setTimeout(function () {
            if (!compact) {
                expandedHeight = header.getBoundingClientRect().height;
            }
            updateReservedSpace(header, reservedSpace);
            updateAnchorOffset(header);
        }, 520);
    }

    function observeHeader(header) {
        const sentinel = header.previousElementSibling;
        if (!sentinel?.matches("[data-page-header-sentinel]")) {
            return;
        }

        const reservedSpace = header.nextElementSibling;
        if (!reservedSpace?.matches("[data-page-header-space]")) {
            return;
        }

        const updateFromScroll = function () {
            const bounds = sentinel.getBoundingClientRect();
            setCompactState(header, reservedSpace, bounds.bottom <= 0);
        };

        if ("IntersectionObserver" in window) {
            const observer = new IntersectionObserver(function (entries) {
                const entry = entries[0];
                setCompactState(
                    header,
                    reservedSpace,
                    !entry.isIntersecting && entry.boundingClientRect.bottom <= 0
                );
            });
            observer.observe(sentinel);
        } else {
            let ticking = false;
            window.addEventListener("scroll", function () {
                if (ticking) {
                    return;
                }

                ticking = true;
                window.requestAnimationFrame(function () {
                    updateFromScroll();
                    ticking = false;
                });
            }, { passive: true });
            updateFromScroll();
        }

        updateAnchorOffset(header);
        updateReservedSpace(header, reservedSpace);

        if ("ResizeObserver" in window) {
            new ResizeObserver(function () {
                updateReservedSpace(header, reservedSpace);
                updateAnchorOffset(header);
            }).observe(header);
        } else {
            window.addEventListener("resize", function () {
                updateReservedSpace(header, reservedSpace);
                updateAnchorOffset(header);
            });
        }
    }

    document.querySelectorAll("[data-page-header]").forEach(observeHeader);
})();
