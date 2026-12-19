(function () {
    "use strict";

    function slugify(text) {
        return text
            .trim()
            .toLowerCase()
            .replace(/[^\w\s-]/g, "")
            .replace(/\s+/g, "-")
            .replace(/-+/g, "-");
    }

    function ensureHeadingIds(headings) {
        const usedIds = new Set(
            Array.from(document.querySelectorAll("[id]"), (element) => element.id)
        );

        headings.forEach((heading) => {
            if (heading.id) {
                return;
            }

            const baseId = slugify(heading.textContent) || "section";
            let id = baseId;
            let suffix = 2;

            while (usedIds.has(id)) {
                id = `${baseId}-${suffix}`;
                suffix += 1;
            }

            heading.id = id;
            usedIds.add(id);
        });
    }

    function appendListItem(list, heading) {
        const item = document.createElement("li");
        const link = document.createElement("a");

        item.className = "tg-toc__item";
        link.className = "internal-link tg-toc__link";
        link.href = `#${encodeURIComponent(heading.id)}`;
        link.textContent = heading.textContent.trim();
        item.appendChild(link);
        list.appendChild(item);

        return item;
    }

    function buildTableOfContents(root) {
        const content = root.closest("article")?.querySelector("[data-toc-content]");
        if (!content) {
            root.closest(".tg-panel")?.remove();
            return;
        }

        const headings = Array.from(content.querySelectorAll("h2, h3, h4"))
            .filter((heading) => heading.textContent.trim());

        if (headings.length === 0) {
            root.closest(".tg-panel")?.remove();
            return;
        }

        ensureHeadingIds(headings);

        const list = document.createElement("ul");
        list.className = "tg-toc";
        let previousItem = null;
        let previousLevel = Number(headings[0].tagName.slice(1));

        headings.forEach((heading) => {
            const level = Number(heading.tagName.slice(1));
            let targetList = list;

            if (previousItem && level > previousLevel) {
                targetList = document.createElement("ul");
                targetList.className = "tg-toc tg-toc--nested";
                previousItem.appendChild(targetList);
            } else if (level < previousLevel && list.parentElement) {
                const nestedListsToClose = previousLevel - level;
                targetList = previousItem.parentElement;
                for (let index = 0; index < nestedListsToClose; index += 1) {
                    if (targetList.parentElement?.classList.contains("tg-toc__item")) {
                        targetList = targetList.parentElement.parentElement;
                    } else {
                        targetList = list;
                        break;
                    }
                }
            } else if (previousItem) {
                targetList = previousItem.parentElement;
            }

            previousItem = appendListItem(targetList, heading);
            previousLevel = level;
        });

        root.appendChild(list);
    }

    document.querySelectorAll("[data-toc]").forEach(buildTableOfContents);
})();
