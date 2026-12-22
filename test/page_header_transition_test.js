const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/scripts/page-header.js"), "utf8");

function setupHeader(reducedMotion = false) {
    let compact = false;
    let onIntersection;
    const animations = [];

    class Element {
        constructor(expanded, collapsed) {
            this.expanded = expanded;
            this.collapsed = collapsed;
        }

        getBoundingClientRect() {
            return compact ? this.collapsed : this.expanded;
        }

        animate(keyframes, options) {
            const animation = { keyframes, options, cancelled: false, cancel() { this.cancelled = true; } };
            animations.push(animation);
            return animation;
        }
    }

    const subtitle = new Element({ left: 10, top: 40 }, { left: 100, top: 10 });
    const telemetry = new Element({ left: 200, top: 40 }, { left: 200, top: 10 });
    const header = {
        classList: {
            contains: () => compact,
            toggle: (_className, state) => { compact = state; }
        },
        previousElementSibling: { matches: () => true },
        nextElementSibling: { matches: () => true, style: {} },
        querySelectorAll: (selector) => {
            const selectors = selector.split(",").map((part) => part.trim());
            return [
                ...(selectors.includes(".tg-telemetry-strip > div > *") ? [telemetry] : []),
                ...(selectors.includes(".tg-page-header-subtitle--context") ? [subtitle] : [])
            ];
        },
        getBoundingClientRect: () => ({ height: compact ? 50 : 100 })
    };
    class IntersectionObserver {
        constructor(callback) { onIntersection = callback; }
        observe() {}
    }
    const window = {
        IntersectionObserver,
        matchMedia: () => ({ matches: reducedMotion }),
        addEventListener() {},
        clearTimeout() {},
        setTimeout() {}
    };
    const document = {
        documentElement: { style: { setProperty() {} } },
        querySelectorAll: () => [header]
    };
    vm.runInNewContext(script, {
        document, window, Element, IntersectionObserver,
        getComputedStyle: () => ({ getPropertyValue: () => "0.3s" })
    });

    return {
        animations,
        setCompact: (state) => onIntersection([{
            isIntersecting: !state,
            boundingClientRect: { bottom: state ? 0 : 1 }
        }])
    };
}

test("animates subtitle and telemetry positions in both directions", () => {
    const header = setupHeader();
    header.setCompact(true);

    assert.equal(header.animations.length, 2);
    assert.equal(header.animations[1].keyframes[0].transform, "translate(-90px, 30px)");
    assert.equal(header.animations[1].options.duration, 300);

    header.setCompact(false);
    assert.equal(header.animations.length, 4);
    assert.equal(header.animations[1].cancelled, true);
    assert.equal(header.animations[3].keyframes[0].transform, "translate(90px, -30px)");
});

test("does not animate positions when reduced motion is requested", () => {
    const header = setupHeader(true);
    header.setCompact(true);
    assert.equal(header.animations.length, 0);
});
