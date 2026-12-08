const blogFilters = document.querySelector(".blog-filters");
const blogSearch = document.querySelector(".blog-search");
const blogSearchInput = document.querySelector("#blog-search-query");
const blogStatus = document.querySelector(".blog-status");
const filterButtons = blogFilters.querySelectorAll("button[data-filter]");
const blogPosts = Array.from(document.querySelectorAll(".blog-post"), (post) => ({
    element: post,
    category: post.dataset.category,
    searchableText: `${post.querySelector("h2").textContent} ${post.querySelector(".blog-meta").textContent} ${post.dataset.keywords || ""}`.toLowerCase(),
}));

let selectedCategory = "all";
let searchTerms = [];
blogFilters.hidden = false;
blogSearch.hidden = false;

function updateBlogResults() {
    let visibleCount = 0;

    blogPosts.forEach(({ element, category, searchableText }) => {
        const matchesCategory = selectedCategory === "all" || category === selectedCategory;
        const matchesSearch = searchTerms.every((term) => searchableText.includes(term));
        element.hidden = !(matchesCategory && matchesSearch);
        if (!element.hidden) visibleCount += 1;
    });

    blogStatus.textContent = visibleCount === 0
        ? "No matching posts. Try another search or category."
        : `${visibleCount} ${visibleCount === 1 ? "article" : "articles"} shown.`;
    blogStatus.classList.toggle("is-visible", searchTerms.length > 0 || visibleCount === 0);
}

blogFilters.addEventListener("click", (event) => {
    const selectedButton = event.target.closest("button[data-filter]");
    if (!selectedButton) return;

    selectedCategory = selectedButton.dataset.filter;

    filterButtons.forEach((button) => {
        button.setAttribute("aria-pressed", String(button === selectedButton));
    });

    updateBlogResults();
});

blogSearch.addEventListener("submit", (event) => {
    event.preventDefault();
    searchTerms = blogSearchInput.value.toLowerCase().match(/[\p{L}\p{N}]+/gu) || [];
    updateBlogResults();
});

blogSearchInput.addEventListener("input", () => {
    if (blogSearchInput.value.trim() || searchTerms.length === 0) return;

    searchTerms = [];
    updateBlogResults();
});

document.querySelectorAll(".blog-like-form").forEach((form) => {
    form.addEventListener("submit", async (event) => {
        event.preventDefault();

        const button = form.querySelector("button");
        const countLabel = form.querySelector(".blog-like-count");
        const error = form.querySelector(".blog-like-error");
        const nextState = form.elements.namedItem("liked");
        button.disabled = true;
        error.textContent = "";

        try {
            const response = await fetch(form.action, {
                method: "POST",
                headers: { Accept: "application/json" },
                body: new URLSearchParams(new FormData(form)),
            });
            if (!response.ok) throw new Error("Like request failed");

            const { liked, count } = await response.json();
            button.setAttribute("aria-pressed", String(liked));
            countLabel.textContent = count;
            nextState.value = liked ? "0" : "1";
        } catch {
            error.textContent = "Couldn’t save your like. Try again.";
        } finally {
            button.disabled = false;
        }
    });
});
