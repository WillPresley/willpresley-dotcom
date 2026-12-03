(function () {
    function applyStoredTheme() {
        var t = localStorage.getItem('t');
        if (t === 'd') {
            document.documentElement.dataset.theme = 'dark';
        } else if (t === 'l') {
            document.documentElement.dataset.theme = 'light';
        } else {
            delete document.documentElement.dataset.theme;
        }
    }

    function setTheme(id) {
        if (id === 's') {
            localStorage.removeItem('t');
        } else {
            localStorage.setItem('t', id);
        }
        applyStoredTheme();
    }

    applyStoredTheme();

    document.addEventListener('DOMContentLoaded', function () {
        ['s', 'd', 'l'].forEach(function (id) {
            var el = document.getElementById(id);
            if (el) {
                el.addEventListener('click', function () {
                    setTheme(id);
                }, false);
            }
        });
    });
})();
