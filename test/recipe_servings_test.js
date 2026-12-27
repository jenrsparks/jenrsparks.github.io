const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const script = fs.readFileSync(path.join(__dirname, "../assets/scripts/recipe-servings.js"), "utf8");

function element(dataset = {}) {
    const listeners = {};
    return {
        dataset,
        attributes: {},
        textContent: "",
        value: "",
        hidden: false,
        disabled: false,
        addEventListener(event, callback) {
            listeners[event] = callback;
        },
        dispatch(event) {
            listeners[event]();
        },
        setAttribute(name, value) {
            this.attributes[name] = value;
        },
        removeAttribute(name) {
            delete this.attributes[name];
        }
    };
}

function setup() {
    const input = element();
    input.value = "4";
    const decrease = element();
    const increase = element();
    const error = element();
    const control = {
        querySelector(selector) {
            return {
                "[data-serving-input]": input,
                "[data-serving-decrease]": decrease,
                "[data-serving-increase]": increase
            }[selector];
        }
    };
    const spirit = element({ servingVolume: "2", servingUnit: "oz" });
    const total = element({ servingVolume: "2.5", servingUnit: "oz" });
    const hiddenVariation = element({ servingVolume: "0.25", servingUnit: "tsp" });
    const garnish = element({ servingVolume: "1", servingUnit: "" });
    const recipes = [
        { dataset: { recipeServingSize: "4" }, querySelectorAll: () => [spirit, total] },
        { dataset: { recipeServingSize: "2" }, querySelectorAll: () => [hiddenVariation, garnish] }
    ];
    const document = {
        querySelector: () => control,
        getElementById: () => error,
        querySelectorAll: () => recipes
    };

    vm.runInNewContext(script, { document });
    return { input, decrease, increase, error, spirit, total, hiddenVariation, garnish };
}

test("buttons scale all recipes from their own authored serving counts", () => {
    const ui = setup();
    ui.increase.dispatch("click");
    assert.equal(ui.input.value, "5");
    assert.equal(ui.spirit.textContent, "2½ oz");
    assert.equal(ui.total.textContent, "3⅛ oz");
    assert.equal(ui.hiddenVariation.textContent, "⅝ tsp");
    assert.equal(ui.garnish.textContent, "2½");

    ui.decrease.dispatch("click");
    assert.equal(ui.input.value, "4");
    assert.equal(ui.spirit.textContent, "2 oz");
    assert.equal(ui.hiddenVariation.textContent, "½ tsp");
});

test("typed whole numbers scale amounts and respect the minimum", () => {
    const ui = setup();
    ui.input.value = "12";
    ui.input.dispatch("input");
    assert.equal(ui.spirit.textContent, "6 oz");
    assert.equal(ui.hiddenVariation.textContent, "1½ tsp");

    ui.input.value = "1";
    ui.input.dispatch("input");
    assert.equal(ui.decrease.disabled, true);
    ui.decrease.dispatch("click");
    assert.equal(ui.input.value, "1");
    ui.increase.dispatch("click");
    assert.equal(ui.input.value, "2");
});

test("invalid inputs show an error without changing amounts", () => {
    const ui = setup();
    ui.increase.dispatch("click");
    for (const value of ["", "0", "-1", "1.5", "9007199254740992"]) {
        ui.input.value = value;
        ui.input.dispatch("input");
        assert.equal(ui.input.attributes["aria-invalid"], "true");
        assert.equal(ui.error.hidden, false);
        assert.equal(ui.spirit.textContent, "2½ oz");
    }

    ui.input.value = "8";
    ui.input.dispatch("input");
    assert.equal(ui.error.hidden, true);
    assert.equal(ui.input.attributes["aria-invalid"], undefined);
    assert.equal(ui.spirit.textContent, "4 oz");
});

test("scaled amounts keep eighth rounding and approximation markers", () => {
    const ui = setup();
    ui.spirit.dataset.servingVolume = "0.1";
    ui.input.value = "4";
    ui.input.dispatch("input");
    assert.equal(ui.spirit.textContent, "~⅛ oz");
    ui.input.value = "5";
    ui.input.dispatch("input");
    assert.equal(ui.spirit.textContent, "⅛ oz");
});
