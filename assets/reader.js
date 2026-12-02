const controls = document.querySelector(".issue-reading-options");
const issue = document.querySelector(".issue-columns");
const feed = document.querySelector(".issue-feed");
const compact = document.querySelector("#toggle-compact");
const size = document.querySelector("#story-text-size");
const sizeKey = "c-news-story-text-size";

compact.addEventListener("click", () => {
    const isCompact = feed.classList.toggle("is-compact");
    compact.textContent = isCompact ? "Expand" : "Collapse";
});

function applyTextSize() {
    issue.style.setProperty("--story-text-scale", Number(size.value) / 100);
}

try {
    const savedSize = sessionStorage.getItem(sizeKey);
    if (Array.from(size.options).some(option => option.value === savedSize)) {
        size.value = savedSize;
    }
} catch {
    // Local HTML previews can run with storage disabled.
}

size.addEventListener("change", () => {
    applyTextSize();
    try {
        sessionStorage.setItem(sizeKey, size.value);
    } catch {
        // The current page still honors the selection.
    }
});

applyTextSize();
controls.hidden = false;
