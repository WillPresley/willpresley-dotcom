(function () {
    function readTheme() {
        try {
            return localStorage.getItem('t');
        } catch (e) {
            return null;
        }
    }

    function writeTheme(id) {
        try {
            if (id === 's') {
                localStorage.removeItem('t');
            } else {
                localStorage.setItem('t', id);
            }
        } catch (e) {
            // Ignore storage errors in restricted contexts
        }
    }

    function applyStoredTheme() {
        var t = readTheme();
        var active = t === 'd' ? 'd' : (t === 'l' ? 'l' : 's');
        if (active === 'd') {
            document.documentElement.dataset.theme = 'dark';
        } else if (active === 'l') {
            document.documentElement.dataset.theme = 'light';
        } else {
            delete document.documentElement.dataset.theme;
        }
        ['s', 'd', 'l'].forEach(function (id) {
            var el = document.getElementById(id);
            if (el) {
                el.setAttribute('aria-pressed', id === active ? 'true' : 'false');
            }
        });
    }

    function setTheme(id) {
        writeTheme(id);
        applyStoredTheme();
    }

    function bindButtons() {
        ['s', 'd', 'l'].forEach(function (id) {
            var el = document.getElementById(id);
            if (el) {
                el.addEventListener('click', function () {
                    setTheme(id);
                }, false);
            }
        });
        applyStoredTheme();
    }

    applyStoredTheme();
    window.addEventListener('pageshow', applyStoredTheme);

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', bindButtons);
    } else {
        bindButtons();
    }
})();
