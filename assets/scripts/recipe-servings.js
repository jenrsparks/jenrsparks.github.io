(function () {
    const control = document.querySelector(".tg-cocktail-serving-control");
    if (!control) return;

    const input = control.querySelector("[data-serving-input]");
    const decrease = control.querySelector("[data-serving-decrease]");
    const increase = control.querySelector("[data-serving-increase]");
    const error = document.getElementById("serving-size-error");
    const recipes = document.querySelectorAll("[data-recipe-serving-size]");
    const fractions = ["", "⅛", "¼", "⅜", "½", "⅝", "¾", "⅞"];
    let servingSize = Number(input.value);

    function formatVolume(value) {
        const eighths = Math.abs(value) * 8;
        const rounded = Math.round(eighths);
        const approximate = Math.abs(eighths - rounded) > Number.EPSILON * Math.max(1, eighths) * 4;
        const whole = Math.floor(rounded / 8);
        const fraction = fractions[rounded % 8];
        const sign = value < 0 && rounded !== 0 ? "-" : "";
        return `${approximate ? "~" : ""}${sign}${whole || !fraction ? whole : ""}${fraction}`;
    }

    function update(size) {
        servingSize = size;
        input.value = String(size);
        input.removeAttribute("aria-invalid");
        error.hidden = true;
        error.textContent = "";
        decrease.disabled = size === 1;
        increase.disabled = size === Number.MAX_SAFE_INTEGER;

        recipes.forEach((recipe) => {
            const scale = size / Number(recipe.dataset.recipeServingSize);
            recipe.querySelectorAll("[data-serving-volume]").forEach((amount) => {
                const unit = amount.dataset.servingUnit;
                const formatted = formatVolume(Number(amount.dataset.servingVolume) * scale);
                amount.textContent = unit ? `${formatted} ${unit}` : formatted;
            });
        });
    }

    input.addEventListener("input", () => {
        const size = Number(input.value);
        if (input.value === "" || !Number.isSafeInteger(size) || size < 1) {
            input.setAttribute("aria-invalid", "true");
            error.textContent = "Enter a whole number between 1 and 9007199254740991.";
            error.hidden = false;
            return;
        }
        update(size);
    });

    decrease.addEventListener("click", () => {
        if (servingSize > 1) update(servingSize - 1);
    });
    increase.addEventListener("click", () => {
        if (servingSize < Number.MAX_SAFE_INTEGER) update(servingSize + 1);
    });

    decrease.disabled = servingSize === 1;
    increase.disabled = servingSize === Number.MAX_SAFE_INTEGER;
})();
