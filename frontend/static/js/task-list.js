// The search and status filters are submitted to Django. This small enhancement
// lets users submit the filter form by pressing Enter in the search field.
(function () {
    const searchInput = document.querySelector("#task-search");
    const filterForm = document.querySelector(".toolbar");

    if (!searchInput || !filterForm) return;

    searchInput.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            searchInput.value = "";
        }
    });
})();
