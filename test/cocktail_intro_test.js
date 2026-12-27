const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/scripts/cocktail-intro.js"), "utf8");

function setup() {
    const state = { width: 500, copyHeight: 200, controlHeight: 60, stacked: false };
    const spacer = { style: {} };
    const copy = {
        getBoundingClientRect: () => ({ height: state.copyHeight, bottom: state.copyHeight })
    };
    const control = {
        getBoundingClientRect: () => ({
            height: state.controlHeight,
            bottom: Number.parseFloat(spacer.style.height) + state.controlHeight
        })
    };
    const intro = {
        querySelector(selector) {
            return {
                ".tg-cocktail-intro-spacer": spacer,
                ".tg-cocktail-serving-wrapper": control,
                ".tg-cocktail-intro-copy": copy
            }[selector];
        },
        getBoundingClientRect: () => ({ width: state.width })
    };
    let observer;
    class ResizeObserver {
        constructor(callback) {
            this.callback = callback;
            observer = this;
        }
        observe() {}
    }

    vm.runInNewContext(script, {
        document: { querySelector: () => intro },
        ResizeObserver,
        getComputedStyle: () => ({ display: state.stacked ? "none" : "block" }),
        requestAnimationFrame: (callback) => { callback(); return 1; },
        cancelAnimationFrame() {}
    });

    return { state, spacer, resize: () => observer.callback() };
}

test("aligns the control with the end of the text and follows size changes", () => {
    const ui = setup();
    assert.ok(Math.abs(Number.parseFloat(ui.spacer.style.height) - 140) < 1);

    ui.state.width = 400;
    ui.state.copyHeight = 120;
    ui.resize();
    assert.ok(Math.abs(Number.parseFloat(ui.spacer.style.height) - 60) < 1);

    ui.state.controlHeight = 80;
    ui.resize();
    assert.ok(Math.abs(Number.parseFloat(ui.spacer.style.height) - 40) < 1);
});

test("does not leave a float spacer for empty text or stacked mobile layout", () => {
    const ui = setup();
    ui.state.width = 300;
    ui.state.copyHeight = 0;
    ui.resize();
    assert.equal(ui.spacer.style.height, "0px");

    ui.state.stacked = true;
    ui.state.width = 250;
    ui.state.copyHeight = 200;
    ui.resize();
    assert.equal(ui.spacer.style.height, "0px");
});
