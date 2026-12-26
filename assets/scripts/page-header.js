(function () {
    "use strict";

    const compactClass = "is-compact";
    const expandThreshold = 24;
    let expandedHeight = null;
    let transitionEndTimer = null;
    let layoutAnimations = [];

    function getTransitionDuration(header) {
        const value = getComputedStyle(header)
            .getPropertyValue("--tg-page-header-transition-time")
            .trim();
        if (value.endsWith("ms")) {
            return Number.parseFloat(value);
        }
        if (value.endsWith("s")) {
            return Number.parseFloat(value) * 1000;
        }
        return 0;
    }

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

        const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
        const animatedElements = Array.from(header.querySelectorAll(
            ".tg-telemetry-strip > div > *, .tg-page-header-subtitle--context"
        ));
        const previousPositions = animatedElements.map(function (element) {
            return [element, element.getBoundingClientRect()];
        });

        layoutAnimations.forEach(function (animation) {
            animation.cancel();
        });
        layoutAnimations = [];
        header.classList.toggle(compactClass, compact);
        updateReservedSpace(header, reservedSpace);
        updateAnchorOffset(header);

        const duration = getTransitionDuration(header);
        if (!reducedMotion && duration > 0 && "animate" in Element.prototype) {
            previousPositions.forEach(function ([element, previousPosition]) {
                const nextPosition = element.getBoundingClientRect();
                const deltaX = previousPosition.left - nextPosition.left;
                const deltaY = previousPosition.top - nextPosition.top;
                if (Math.abs(deltaX) < 0.5 && Math.abs(deltaY) < 0.5) {
                    return;
                }

                layoutAnimations.push(element.animate([
                    { transform: `translate(${deltaX}px, ${deltaY}px)` },
                    { transform: "translate(0, 0)" }
                ], {
                    duration,
                    easing: "ease",
                    fill: "both"
                }));
            });
        }

        window.clearTimeout(transitionEndTimer);
        transitionEndTimer = window.setTimeout(function () {
            if (!compact) {
                expandedHeight = header.getBoundingClientRect().height;
            }
            updateReservedSpace(header, reservedSpace);
            updateAnchorOffset(header);
        }, duration + 20);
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
            const compact = header.classList.contains(compactClass);
            setCompactState(
                header,
                reservedSpace,
                compact ? bounds.bottom < expandThreshold : bounds.bottom <= 0
            );
        };

        if ("IntersectionObserver" in window) {
            [0, expandThreshold].forEach(function (threshold) {
                const observer = new IntersectionObserver(updateFromScroll, {
                    rootMargin: `-${threshold}px 0px 0px 0px`
                });
                observer.observe(sentinel);
            });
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
