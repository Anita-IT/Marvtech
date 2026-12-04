const blogFilters = document.querySelector(".blog-filters");
const blogPosts = document.querySelectorAll(".blog-post");
const blogStatus = document.querySelector(".blog-status");
const filterButtons = blogFilters.querySelectorAll("button[data-filter]");

blogFilters.hidden = false;

blogFilters.addEventListener("click", (event) => {
    const selectedButton = event.target.closest("button[data-filter]");
    if (!selectedButton) return;

    const category = selectedButton.dataset.filter;
    let visibleCount = 0;

    filterButtons.forEach((button) => {
        button.setAttribute("aria-pressed", String(button === selectedButton));
    });

    blogPosts.forEach((post) => {
        const matches = category === "all" || post.dataset.category === category;
        post.hidden = !matches;
        if (matches) visibleCount += 1;
    });

    blogStatus.textContent = `${visibleCount} ${visibleCount === 1 ? "article" : "articles"} shown.`;
});
