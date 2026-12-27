(function () {
    const intro = document.querySelector(".tg-cocktail-intro");
    if (!intro) return;

    const spacer = intro.querySelector(".tg-cocktail-intro-spacer");
    const control = intro.querySelector(".tg-cocktail-serving-wrapper");
    const copy = intro.querySelector(".tg-cocktail-intro-copy");
    let frame;

    function alignControl() {
        spacer.style.height = "0px";
        if (getComputedStyle(spacer).display === "none") return;

        let low = 0;
        let high = copy.getBoundingClientRect().height;
        // Moving the float changes line wrapping, so measure the resulting text
        // at each position rather than assuming its height stays constant.
        while (high - low > 1) {
            const middle = (low + high) / 2;
            spacer.style.height = `${middle}px`;
            if (control.getBoundingClientRect().bottom <= copy.getBoundingClientRect().bottom) {
                low = middle;
            } else {
                high = middle;
            }
        }
        spacer.style.height = `${low}px`;
    }

    function scheduleAlignment() {
        cancelAnimationFrame(frame);
        frame = requestAnimationFrame(alignControl);
    }

    if (typeof ResizeObserver !== "undefined") {
        let introWidth;
        let controlHeight;
        const observer = new ResizeObserver(() => {
            const width = intro.getBoundingClientRect().width;
            const height = control.getBoundingClientRect().height;
            if (width !== introWidth || height !== controlHeight) {
                introWidth = width;
                controlHeight = height;
                scheduleAlignment();
            }
        });
        observer.observe(intro);
        observer.observe(control);
    } else {
        window.addEventListener("resize", scheduleAlignment);
        control.addEventListener("input", scheduleAlignment);
    }
    if (document.fonts) document.fonts.ready.then(scheduleAlignment);
    scheduleAlignment();
})();
