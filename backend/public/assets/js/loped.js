/* ============================================================
   LoPed frontend behaviour
   Connects the Blade pages to the Laravel REST API at /api/v1.
   ============================================================ */

(function () {
    'use strict';

    var API_BASE = '/api/v1';
    var TOKEN_KEY = 'loped_token';
    var USER_KEY = 'loped_user';
    var THEME_KEY = 'loped_theme';
    var notificationItems = null;
    var notificationLoading = false;

    var icons = {
        person:
            '<svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>',
        trophy:
            '<svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 21h8"></path><path d="M12 17v4"></path><path d="M7 4h10v5a5 5 0 0 1-10 0V4Z"></path><path d="M7 6H4a3 3 0 0 0 3 3"></path><path d="M17 6h3a3 3 0 0 1-3 3"></path></svg>',
        lock:
            '<svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="4" y="10" width="16" height="10" rx="2"></rect><path d="M8 10V7a4 4 0 0 1 8 0v3"></path></svg>',
        arrowLeft:
            '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg>',
        chevron:
            '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"></polyline></svg>'
    };

    /* --------------------------------------------------------
       Small helpers
       -------------------------------------------------------- */

    function byId(id) {
        return document.getElementById(id);
    }

    function escapeHtml(value) {
        return String(value === null || value === undefined ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function initials(name) {
        var parts = String(name || '')
            .trim()
            .split(/\s+/)
            .filter(Boolean);

        if (!parts.length) {
            return 'L';
        }

        if (parts.length === 1) {
            return parts[0].slice(0, 2).toUpperCase();
        }

        return (parts[0].charAt(0) + parts[1].charAt(0)).toUpperCase();
    }

    function formatDate(value) {
        if (!value) {
            return '—';
        }

        var date = new Date(
            String(value).length === 10 ? value + 'T00:00:00' : value
        );

        if (Number.isNaN(date.getTime())) {
            return value;
        }

        return new Intl.DateTimeFormat('id-ID', {
            day: 'numeric',
            month: 'short',
            year: 'numeric'
        }).format(date);
    }

    function organizerName(item) {
        return (
            item.penyelenggara ||
            (item.pemosting && item.pemosting.nama) ||
            'Penyelenggara'
        );
    }

    function quotaLabel(item) {
        if (
            item.kuota === null ||
            item.kuota === undefined ||
            item.kuota === ''
        ) {
            return '∞';
        }

        return item.kuota;
    }

    function readUser() {
        try {
            return JSON.parse(window.localStorage.getItem(USER_KEY) || 'null');
        } catch (error) {
            return null;
        }
    }

    function getToken() {
        return window.localStorage.getItem(TOKEN_KEY) || '';
    }

    function getUser() {
        return readUser();
    }

    function setAuth(token, user) {
        if (token) {
            window.localStorage.setItem(TOKEN_KEY, token);
        }

        if (user) {
            window.localStorage.setItem(USER_KEY, JSON.stringify(user));
        }
    }

    function clearAuth() {
        window.localStorage.removeItem(TOKEN_KEY);
        window.localStorage.removeItem(USER_KEY);
    }

    function getStatusLabel(status) {
        if (status === 'terbit') {
            return 'Dibuka';
        }

        if (status === 'ditutup') {
            return 'Ditutup';
        }

        return 'Draft';
    }

    function statusBadge(status) {
        var css = status === 'terbit' ? 'badge-green' : 'badge-gray';

        return (
            '<span class="badge ' +
            css +
            '">' +
            escapeHtml(getStatusLabel(status)) +
            '</span>'
        );
    }

    /* --------------------------------------------------------
       API client
       -------------------------------------------------------- */

    async function api(path, options) {
        options = options || {};

        var method = options.method || 'GET';
        var body = options.body === undefined ? null : options.body;
        var useAuth = options.auth !== false;
        var token = getToken();
        var headers = { Accept: 'application/json' };
        var payload;

        if (useAuth && token) {
            headers.Authorization = 'Bearer ' + token;
        }

        if (body !== null) {
            headers['Content-Type'] = 'application/json';
            payload = JSON.stringify(body);
        }

        var response = await fetch(API_BASE + path, {
            method: method,
            headers: headers,
            body: payload
        });

        var data = null;

        try {
            data = await response.json();
        } catch (error) {
            data = null;
        }

        if (!response.ok) {
            if (response.status === 401 && useAuth && token) {
                clearAuth();
                renderAuth();
            }

            var apiError = new Error(
                (data && data.message) || 'Terjadi kesalahan pada server.'
            );
            apiError.status = response.status;
            apiError.payload = data;

            throw apiError;
        }

        return data;
    }

    /* --------------------------------------------------------
       Toasts
       -------------------------------------------------------- */

    function toast(message, type) {
        var stack = byId('toast-stack');

        if (!stack || !message) {
            return;
        }

        var element = document.createElement('div');
        element.className = 'toast toast-' + (type || 'info');
        element.textContent = message;
        stack.appendChild(element);

        window.setTimeout(function () {
            element.classList.add('toast-out');
            window.setTimeout(function () {
                element.remove();
            }, 250);
        }, 3200);
    }

    function setButtonLoading(button, loading, loadingText, idleText) {
        if (!button) {
            return;
        }

        if (loading) {
            if (!button.dataset.idleText) {
                button.dataset.idleText = button.textContent;
            }

            button.disabled = true;
            button.textContent = loadingText || 'Loading...';
            return;
        }

        button.disabled = false;
        button.textContent =
            idleText || button.dataset.idleText || button.textContent;
    }

    /* --------------------------------------------------------
       Card & state templates
       -------------------------------------------------------- */

    function cardHtml(item) {
        var organizer = organizerName(item);
        var poster = item.gambar
            ? '<img src="' +
              escapeHtml(item.gambar) +
              '" alt="' +
              escapeHtml(item.judul || 'Poster lomba') +
              '" loading="lazy">'
            : '<div class="thumb-placeholder" aria-hidden="true">' +
              icons.trophy +
              '</div>';

        return (
            '<a class="lomba-card" href="/competitions/' +
            encodeURIComponent(item.id) +
            '" aria-label="' +
            escapeHtml(item.judul || 'Detail lomba') +
            '">' +
            '<div class="lomba-thumb">' +
            poster +
            '</div>' +
            '<div class="lomba-meta">' +
            '<div class="lomba-org">' +
            '<span class="avatar">' +
            escapeHtml(initials(organizer)) +
            '</span>' +
            '<span class="org-name" title="' +
            escapeHtml(organizer) +
            '">' +
            escapeHtml(organizer) +
            '</span>' +
            '</div>' +
            '<div class="lomba-quota" title="Kuota">' +
            icons.person +
            '<span>' +
            escapeHtml(quotaLabel(item)) +
            '</span>' +
            '</div>' +
            '</div>' +
            '</a>'
        );
    }

    function emptyStateHtml(title, message) {
        return (
            '<div class="state">' +
            '<div class="state-icon">' +
            icons.trophy +
            '</div>' +
            '<h3>' +
            escapeHtml(title) +
            '</h3>' +
            '<p>' +
            escapeHtml(message) +
            '</p>' +
            '</div>'
        );
    }

    function authStateHtml(title, message, actionLabel, mode) {
        mode = mode || 'login';

        return (
            '<div class="state">' +
            '<div class="state-icon">' +
            icons.lock +
            '</div>' +
            '<h3>' +
            escapeHtml(title) +
            '</h3>' +
            '<p>' +
            escapeHtml(message) +
            '</p>' +
            '<button type="button" class="btn btn-primary state-btn" data-auth-open="' +
            escapeHtml(mode) +
            '">' +
            escapeHtml(actionLabel || 'Sign In') +
            '</button>' +
            '</div>'
        );
    }

    function skeletonHtml(count) {
        var output = '';
        var index;

        for (index = 0; index < count; index += 1) {
            output +=
                '<div class="lomba-card skeleton-card" aria-hidden="true">' +
                '<div class="lomba-thumb skeleton-block"></div>' +
                '<div class="lomba-meta">' +
                '<div class="lomba-org">' +
                '<span class="avatar skeleton-avatar"></span>' +
                '<span class="skeleton-line" style="width:112px"></span>' +
                '</div>' +
                '<span class="skeleton-line" style="width:44px"></span>' +
                '</div>' +
                '</div>';
        }

        return output;
    }

    function detailSkeletonHtml() {
        return (
            '<div class="detail-grid" aria-hidden="true">' +
            '<div class="detail-poster skeleton-block"></div>' +
            '<div>' +
            '<div class="skeleton-line" style="width:120px;margin-bottom:18px"></div>' +
            '<div class="skeleton-line" style="width:80%;height:34px;margin-bottom:14px"></div>' +
            '<div class="skeleton-line" style="width:55%;margin-bottom:28px"></div>' +
            '<div class="skeleton-line" style="width:100%;margin-bottom:10px"></div>' +
            '<div class="skeleton-line" style="width:92%;margin-bottom:10px"></div>' +
            '<div class="skeleton-line" style="width:70%"></div>' +
            '</div>' +
            '</div>'
        );
    }

    /* --------------------------------------------------------
       Authentication UI
       -------------------------------------------------------- */

    function renderAuth() {
        var guest = byId('nav-auth-guest');
        var userBox = byId('nav-auth-user');

        if (!guest || !userBox) {
            return;
        }

        var token = getToken();
        var user = getUser();

        if (token && user) {
            guest.classList.add('hidden');
            userBox.classList.remove('hidden');

            var nameEl = byId('nav-user-name');
            var avatarEl = byId('nav-avatar');

            if (nameEl) {
                nameEl.textContent = user.nama || user.email || 'User';
                nameEl.title = user.nama || '';
            }

            if (avatarEl) {
                avatarEl.textContent = initials(user.nama || user.email || 'U');
            }

            return;
        }

        if (token && !user) {
            clearAuth();
        }

        guest.classList.remove('hidden');
        userBox.classList.add('hidden');
    }

    function initAuthModal() {
        var modal = byId('auth-modal');

        if (!modal) {
            return;
        }

        var modalTitle = byId('auth-modal-title');
        var modalSub = byId('auth-modal-sub');
        var authError = byId('auth-error');
        var loginForm = byId('login-form');
        var registerForm = byId('register-form');

        function hideError() {
            authError.textContent = '';
            authError.hidden = true;
        }

        function showError(message) {
            authError.textContent = message;
            authError.hidden = false;
        }

        function setMode(mode) {
            var isLogin = mode !== 'register';

            modal.dataset.mode = isLogin ? 'login' : 'register';
            modalTitle.textContent = isLogin ? 'Sign In' : 'Sign Up';
            modalSub.textContent = isLogin
                ? 'Masuk untuk menjelajahi dan mengikuti lomba.'
                : 'Buat akun LoPed untuk mulai berkompetisi.';

            loginForm.classList.toggle('hidden', !isLogin);
            registerForm.classList.toggle('hidden', isLogin);
            hideError();

            window.setTimeout(function () {
                var firstInput = isLogin
                    ? byId('login-email')
                    : byId('register-nama');

                if (firstInput) {
                    firstInput.focus();
                }
            }, 60);
        }

        function open(mode) {
            setMode(mode || 'login');
            modal.hidden = false;
            modal.setAttribute('aria-hidden', 'false');
            document.body.classList.add('modal-open');
        }

        function close() {
            modal.hidden = true;
            modal.setAttribute('aria-hidden', 'true');
            document.body.classList.remove('modal-open');
            loginForm.reset();
            registerForm.reset();
            hideError();
        }

        document.addEventListener('click', function (event) {
            var opener = event.target.closest('[data-auth-open]');

            if (opener) {
                event.preventDefault();
                open(opener.getAttribute('data-auth-open'));
                return;
            }

            var closer = event.target.closest('[data-auth-close]');

            if (closer) {
                event.preventDefault();
                close();
                return;
            }

            var switcher = event.target.closest('[data-auth-switch]');

            if (switcher) {
                event.preventDefault();
                setMode(switcher.getAttribute('data-auth-switch'));
            }
        });

        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape' && !modal.hidden) {
                close();
            }
        });

        loginForm.addEventListener('submit', async function (event) {
            event.preventDefault();
            hideError();

            var button = byId('login-submit');
            var email = byId('login-email').value.trim();
            var password = byId('login-password').value;

            if (!email || !password) {
                showError('Email dan kata sandi wajib diisi.');
                return;
            }

            setButtonLoading(button, true, 'Signing in...');

            try {
                var response = await api('/auth/login', {
                    method: 'POST',
                    body: { email: email, password: password },
                    auth: false
                });

                setAuth(response.data.token, response.data.user);
                toast(
                    'Login berhasil. Selamat datang, ' +
                        response.data.user.nama +
                        '!',
                    'success'
                );
                close();

                window.setTimeout(function () {
                    window.location.reload();
                }, 400);
            } catch (error) {
                showError(error.message || 'Login gagal.');
            } finally {
                setButtonLoading(button, false, null, 'Sign In');
            }
        });

        registerForm.addEventListener('submit', async function (event) {
            event.preventDefault();
            hideError();

            var button = byId('register-submit');
            var nama = byId('register-nama').value.trim();
            var email = byId('register-email').value.trim();
            var password = byId('register-password').value;
            var confirmation = byId('register-password-confirmation').value;

            if (!nama || !email || !password) {
                showError('Nama, email, dan kata sandi wajib diisi.');
                return;
            }

            if (password.length < 8) {
                showError('Kata sandi minimal 8 karakter.');
                return;
            }

            if (password !== confirmation) {
                showError('Konfirmasi kata sandi tidak cocok.');
                return;
            }

            setButtonLoading(button, true, 'Creating account...');

            try {
                var response = await api('/auth/register', {
                    method: 'POST',
                    body: {
                        nama: nama,
                        email: email,
                        password: password,
                        password_confirmation: confirmation
                    },
                    auth: false
                });

                setAuth(response.data.token, response.data.user);
                toast(
                    'Akun berhasil dibuat. Selamat datang, ' +
                        response.data.user.nama +
                        '!',
                    'success'
                );
                close();

                window.setTimeout(function () {
                    window.location.reload();
                }, 400);
            } catch (error) {
                showError(error.message || 'Registrasi gagal.');
            } finally {
                setButtonLoading(button, false, null, 'Sign Up');
            }
        });
    }

    async function handleLogout() {
        var button = byId('nav-logout');

        if (button) {
            button.disabled = true;
        }

        try {
            await api('/auth/logout', { method: 'POST', body: {} });
        } catch (error) {
            // The local session is cleared regardless of the server response.
        }

        clearAuth();
        notificationItems = null;
        toast('Anda telah logout.', 'success');

        window.setTimeout(function () {
            window.location.reload();
        }, 350);
    }

    /* --------------------------------------------------------
       Notifications
       -------------------------------------------------------- */

    function pad2(value) {
        return value < 10 ? '0' + value : String(value);
    }

    function formatNotificationDate(value) {
        var normalized = value;

        if (
            typeof value === 'string' &&
            /^\d{4}-\d{2}-\d{2}$/.test(value)
        ) {
            normalized = value + 'T00:00:00';
        }

        var date = new Date(normalized || Date.now());

        if (Number.isNaN(date.getTime())) {
            return '—';
        }

        return (
            pad2(date.getDate()) +
            '/' +
            pad2(date.getMonth() + 1) +
            '/' +
            date.getFullYear()
        );
    }

    function daysAgo(days) {
        var date = new Date();
        date.setDate(date.getDate() - days);
        return date;
    }

    function notificationMessage(registration) {
        var status = registration && registration.status;
        var lomba = registration && registration.lomba;

        if (status === 'dibatalkan') {
            return 'Pendaftaran lomba kamu dibatalkan';
        }

        if (lomba) {
            var closedAt = lomba.tanggal_tutup
                ? new Date(lomba.tanggal_tutup + 'T23:59:59')
                : null;

            if (
                (closedAt && closedAt.getTime() < Date.now()) ||
                lomba.status === 'ditutup'
            ) {
                return 'Send you certificate';
            }
        }

        return 'Pendaftaran lomba kamu berhasil';
    }

    function notificationsFromRegistrations(registrations) {
        return registrations
            .map(function (registration) {
                var lomba = registration && registration.lomba;

                if (!lomba) {
                    return null;
                }

                var dateValue =
                    registration.tanggal_daftar || lomba.created_at || null;

                return {
                    name: organizerName(lomba),
                    message: notificationMessage(registration),
                    date: formatNotificationDate(dateValue),
                    timestamp: dateValue
                        ? new Date(String(dateValue)).getTime() || 0
                        : 0
                };
            })
            .filter(Boolean)
            .sort(function (first, second) {
                return second.timestamp - first.timestamp;
            });
    }

    function fallbackNotifications() {
        return [
            {
                name: 'BEM Fakultas Teknik',
                message: 'Send you certificate',
                date: formatNotificationDate(daysAgo(1))
            },
            {
                name: 'HIMSI Universitas Indonesia',
                message: 'Pendaftaran lomba kamu berhasil',
                date: formatNotificationDate(daysAgo(3))
            },
            {
                name: 'LoPed Official',
                message:
                    'Selamat datang di LoPed! Jelajahi lomba pertamamu.',
                date: formatNotificationDate(daysAgo(6))
            },
            {
                name: 'Komunitas Desain Nusantara',
                message: 'Lomba favoritmu segera ditutup, segera daftar!',
                date: formatNotificationDate(daysAgo(9))
            }
        ];
    }

    function notificationItemHtml(item) {
        return (
            '<div class="notification-item" role="listitem">' +
            '<span class="notification-avatar" aria-hidden="true">' +
            escapeHtml(initials(item.name)) +
            '</span>' +
            '<div class="notification-copy">' +
            '<span class="notification-name" title="' +
            escapeHtml(item.name) +
            '">' +
            escapeHtml(item.name) +
            '</span>' +
            '<span class="notification-message">' +
            escapeHtml(item.message) +
            '</span>' +
            '<span class="notification-date">' +
            escapeHtml(item.date) +
            '</span>' +
            '</div>' +
            '</div>'
        );
    }

    function renderNotifications(items) {
        var list = byId('notification-list');

        if (!list) {
            return;
        }

        if (!items || !items.length) {
            list.innerHTML =
                '<div class="notification-empty">Belum ada notifikasi.</div>';
            return;
        }

        list.innerHTML = items
            .slice(0, 20)
            .map(notificationItemHtml)
            .join('');

        var dot = byId('nav-bell-dot');

        if (dot) {
            dot.classList.remove('hidden');
        }
    }

    async function loadNotifications(force) {
        if (notificationLoading) {
            return;
        }

        if (notificationItems && !force) {
            renderNotifications(notificationItems);
            return;
        }

        if (!getToken()) {
            notificationItems = fallbackNotifications();
            renderNotifications(notificationItems);
            return;
        }

        notificationLoading = true;

        try {
            var response = await api('/pendaftaran');
            var registrations = Array.isArray(response.data)
                ? response.data
                : [];

            notificationItems = notificationsFromRegistrations(registrations);

            if (!notificationItems.length) {
                notificationItems = fallbackNotifications();
            }
        } catch (error) {
            notificationItems = fallbackNotifications();
        } finally {
            notificationLoading = false;
        }

        renderNotifications(notificationItems);
    }

    function initNotifications() {
        var root = byId('nav-notification');
        var bell = byId('nav-bell');
        var dropdown = byId('notification-dropdown');

        if (!root || !bell || !dropdown) {
            return;
        }

        function isOpen() {
            return !dropdown.classList.contains('hidden');
        }

        function positionDropdown() {
            if (window.innerWidth <= 620) {
                var rect = bell.getBoundingClientRect();
                var width = Math.min(330, window.innerWidth - 32);
                var left = Math.min(
                    Math.max(rect.right - width, 16),
                    window.innerWidth - width - 16
                );

                dropdown.style.position = 'fixed';
                dropdown.style.top = rect.bottom + 12 + 'px';
                dropdown.style.left = left + 'px';
                dropdown.style.right = 'auto';
                dropdown.style.width = width + 'px';
                dropdown.style.maxWidth = 'none';
                return;
            }

            dropdown.style.position = '';
            dropdown.style.top = '';
            dropdown.style.left = '';
            dropdown.style.right = '';
            dropdown.style.width = '';
            dropdown.style.maxWidth = '';
        }

        function close() {
            if (!isOpen()) {
                return;
            }

            dropdown.classList.add('hidden');
            bell.classList.remove('is-active');
            bell.setAttribute('aria-expanded', 'false');
        }

        function open() {
            dropdown.classList.remove('hidden');
            bell.classList.add('is-active');
            bell.setAttribute('aria-expanded', 'true');
            positionDropdown();

            var dot = byId('nav-bell-dot');

            if (dot) {
                dot.classList.add('hidden');
            }

            loadNotifications();
        }

        bell.addEventListener('click', function (event) {
            event.preventDefault();
            event.stopPropagation();

            if (isOpen()) {
                close();
            } else {
                open();
            }
        });

        document.addEventListener('click', function (event) {
            if (!isOpen() || root.contains(event.target)) {
                return;
            }

            close();
        });

        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape') {
                close();
            }
        });

        window.addEventListener('resize', function () {
            if (isOpen()) {
                positionDropdown();
            }
        });

        if (getToken()) {
            loadNotifications();
        }
    }

    /* --------------------------------------------------------
       Theme (light / dark)
       -------------------------------------------------------- */

    function currentTheme() {
        return document.documentElement.getAttribute('data-theme') === 'dark'
            ? 'dark'
            : 'light';
    }

    function syncThemeMeta(theme) {
        var meta = document.querySelector('meta[name="theme-color"]');

        if (meta) {
            meta.setAttribute(
                'content',
                theme === 'dark' ? '#0f172a' : '#ffffff'
            );
        }
    }

    function updateThemeToggle(theme) {
        var button = byId('theme-toggle');

        if (!button) {
            return;
        }

        var isDark = theme === 'dark';

        button.setAttribute('aria-pressed', isDark ? 'true' : 'false');
        button.setAttribute(
            'aria-label',
            isDark ? 'Aktifkan mode terang' : 'Aktifkan mode gelap'
        );
        button.title = isDark ? 'Mode terang' : 'Mode gelap';
    }

    function applyTheme(theme, persist) {
        var next = theme === 'dark' ? 'dark' : 'light';

        document.documentElement.setAttribute('data-theme', next);
        syncThemeMeta(next);
        updateThemeToggle(next);

        if (!persist) {
            return;
        }

        try {
            window.localStorage.setItem(THEME_KEY, next);
        } catch (error) {
            // Theme persistence is best-effort when storage is unavailable.
        }
    }

    function initThemeToggle() {
        var button = byId('theme-toggle');

        updateThemeToggle(currentTheme());

        if (button) {
            button.addEventListener('click', function (event) {
                event.preventDefault();
                applyTheme(
                    currentTheme() === 'dark' ? 'light' : 'dark',
                    true
                );
            });
        }

        window.addEventListener('storage', function (event) {
            if (event.key === THEME_KEY) {
                applyTheme(
                    event.newValue === 'dark' ? 'dark' : 'light',
                    false
                );
            }
        });
    }

    /* --------------------------------------------------------
       Search
       -------------------------------------------------------- */

    function initSearch() {
        var form = byId('nav-search-form');
        var input = byId('nav-search-input');

        if (!form || !input) {
            return;
        }

        form.addEventListener('submit', function (event) {
            event.preventDefault();

            var query = input.value.trim();

            window.location.href = query
                ? '/?q=' + encodeURIComponent(query)
                : '/';
        });
    }

    /* --------------------------------------------------------
       Grid error handling
       -------------------------------------------------------- */

    function handleGridError(grid, error) {
        if (error && error.status === 401) {
            grid.innerHTML = authStateHtml(
                'Sesi berakhir',
                'Silakan masuk kembali untuk melanjutkan.',
                'Sign In',
                'login'
            );
            return;
        }

        grid.innerHTML = emptyStateHtml(
            'Gagal memuat data',
            (error && error.message) || 'Silakan coba lagi beberapa saat lagi.'
        );
    }

    /* --------------------------------------------------------
       Explore
       -------------------------------------------------------- */

    async function initExplore() {
        var grid = byId('competition-grid');

        if (!grid) {
            return;
        }

        var params = new URLSearchParams(window.location.search);
        var query = (params.get('q') || '').trim();
        var input = byId('nav-search-input');

        if (input && query) {
            input.value = query;
        }

        if (!getToken()) {
            grid.innerHTML = authStateHtml(
                'Masuk untuk menjelajahi lomba',
                'Login atau buat akun LoPed untuk melihat seluruh kompetisi yang tersedia.',
                'Sign In',
                'login'
            );
            return;
        }

        grid.innerHTML = skeletonHtml(6);

        try {
            var search = new URLSearchParams({
                per_page: '50',
                status: 'terbit'
            });

            if (query) {
                search.set('q', query);
            }

            var response = await api('/lomba?' + search.toString());
            var items = Array.isArray(response.data) ? response.data : [];
            var toolbar = byId('explore-toolbar');
            var title = byId('explore-result-title');
            var count = byId('explore-result-count');

            if (query) {
                if (toolbar) {
                    toolbar.classList.remove('hidden');
                }

                if (title) {
                    title.textContent = 'Hasil pencarian';
                }

                if (count) {
                    count.textContent =
                        items.length +
                        ' lomba ditemukan untuk “' +
                        query +
                        '”';
                }
            }

            if (!items.length) {
                grid.innerHTML = emptyStateHtml(
                    'Belum ada lomba',
                    query
                        ? 'Tidak ada lomba yang cocok dengan pencarianmu.'
                        : 'Belum ada lomba yang tersedia saat ini.'
                );
                return;
            }

            grid.innerHTML = items.map(cardHtml).join('');
        } catch (error) {
            handleGridError(grid, error);
        }
    }

    /* --------------------------------------------------------
       My Own Competition
       -------------------------------------------------------- */

    async function initMyCompetitions() {
        var grid = byId('competition-grid');

        if (!grid) {
            return;
        }

        if (!getToken()) {
            grid.innerHTML = authStateHtml(
                'Masuk untuk melihat lomba Anda',
                'Login untuk melihat dan mengelola kompetisi milikmu.',
                'Sign In',
                'login'
            );
            return;
        }

        var user = getUser();

        if (!user) {
            clearAuth();
            renderAuth();
            grid.innerHTML = authStateHtml(
                'Masuk untuk melihat lomba Anda',
                'Login untuk melihat dan mengelola kompetisi milikmu.',
                'Sign In',
                'login'
            );
            return;
        }

        grid.innerHTML = skeletonHtml(3);

        try {
            var response = await api('/lomba?per_page=50');
            var items = (
                Array.isArray(response.data) ? response.data : []
            ).filter(function (item) {
                return (
                    item.pemosting &&
                    String(item.pemosting.id) === String(user.id)
                );
            });

            if (!items.length) {
                grid.innerHTML = emptyStateHtml(
                    'Belum ada lomba',
                    'Anda belum membuat lomba. Mulai dengan menekan tombol “+ Create New Competition”.'
                );
                return;
            }

            grid.innerHTML = items.map(cardHtml).join('');
        } catch (error) {
            handleGridError(grid, error);
        }
    }

    /* --------------------------------------------------------
       History
       -------------------------------------------------------- */

    async function initHistory() {
        var grid = byId('competition-grid');

        if (!grid) {
            return;
        }

        if (!getToken()) {
            grid.innerHTML = authStateHtml(
                'Masuk untuk melihat riwayat',
                'Login untuk melihat lomba yang pernah kamu ikuti.',
                'Sign In',
                'login'
            );
            return;
        }

        grid.innerHTML = skeletonHtml(3);

        try {
            var response = await api('/pendaftaran');
            var registrations = Array.isArray(response.data)
                ? response.data
                : [];
            var seen = {};
            var items = [];

            registrations.forEach(function (registration) {
                var lomba = registration && registration.lomba;

                if (!lomba || seen[lomba.id]) {
                    return;
                }

                seen[lomba.id] = true;
                items.push(lomba);
            });

            if (!items.length) {
                grid.innerHTML = emptyStateHtml(
                    'Belum ada riwayat',
                    'Kamu belum mengikuti lomba. Jelajahi kompetisi dan daftar lomba pertamamu.'
                );
                return;
            }

            grid.innerHTML = items.map(cardHtml).join('');
        } catch (error) {
            handleGridError(grid, error);
        }
    }

    /* --------------------------------------------------------
       Create competition
       -------------------------------------------------------- */

    function updateSelectPlaceholder(select) {
        if (!select) {
            return;
        }

        select.classList.toggle('is-placeholder', !select.value);
    }

    function clearFormFeedback(form) {
        form.querySelectorAll('[data-error-for]').forEach(function (element) {
            element.textContent = '';
            element.classList.remove('is-visible');
        });

        form.querySelectorAll('.is-invalid').forEach(function (element) {
            element.classList.remove('is-invalid');
        });

        var alert = byId('create-alert');

        if (alert) {
            alert.hidden = true;
            alert.textContent = '';
        }
    }

    function flattenErrors(errors) {
        var result = {};

        Object.keys(errors || {}).forEach(function (key) {
            var value = errors[key];
            result[key] = Array.isArray(value)
                ? value[0]
                : String(value);
        });

        return result;
    }

    function applyFieldErrors(form, errors) {
        Object.keys(errors || {}).forEach(function (field) {
            var input = form.querySelector('[name="' + field + '"]');
            var errorElement = form.querySelector(
                '[data-error-for="' + field + '"]'
            );

            if (input) {
                input.classList.add('is-invalid');
            }

            if (errorElement) {
                errorElement.textContent = errors[field];
                errorElement.classList.add('is-visible');
            }
        });
    }

    function showFormAlert(message) {
        var alert = byId('create-alert');

        if (!alert) {
            return;
        }

        alert.textContent = message;
        alert.hidden = false;
    }

    async function initCreate() {
        var form = byId('create-form');
        var guard = byId('create-auth-state');

        if (!form || !guard) {
            return;
        }

        if (!getToken()) {
            form.classList.add('hidden');
            guard.classList.remove('hidden');
            guard.innerHTML = authStateHtml(
                'Masuk untuk membuat lomba',
                'Anda perlu masuk terlebih dahulu sebelum membuat kompetisi baru.',
                'Sign In',
                'login'
            );
            return;
        }

        guard.classList.add('hidden');
        form.classList.remove('hidden');

        var categorySelect = byId('kategori_id');

        try {
            var categoryResponse = await api('/kategori');
            var categories = Array.isArray(categoryResponse.data)
                ? categoryResponse.data
                : [];

            categories.forEach(function (category) {
                var option = document.createElement('option');
                option.value = category.id;
                option.textContent = category.nama;
                categorySelect.appendChild(option);
            });
        } catch (error) {
            toast(
                'Gagal memuat kategori: ' +
                    (error.message || 'silakan coba lagi.'),
                'error'
            );
        }

        updateSelectPlaceholder(categorySelect);
        categorySelect.addEventListener('change', function () {
            updateSelectPlaceholder(categorySelect);
        });

        form.addEventListener('submit', async function (event) {
            event.preventDefault();
            clearFormFeedback(form);

            var values = {
                judul: byId('judul').value.trim(),
                deskripsi: byId('deskripsi').value.trim(),
                kategori_id: categorySelect.value,
                tanggal_buka: byId('tanggal_buka').value,
                tanggal_tutup: byId('tanggal_tutup').value,
                kuota: byId('kuota').value.trim()
            };

            var errors = {};

            if (!values.judul) {
                errors.judul = 'Title wajib diisi.';
            }

            if (!values.deskripsi) {
                errors.deskripsi = 'Description wajib diisi.';
            }

            if (!values.kategori_id) {
                errors.kategori_id = 'Category wajib dipilih.';
            }

            if (!values.tanggal_buka) {
                errors.tanggal_buka = 'Tanggal buka wajib diisi.';
            }

            if (!values.tanggal_tutup) {
                errors.tanggal_tutup = 'Tanggal tutup wajib diisi.';
            }

            if (
                values.tanggal_buka &&
                values.tanggal_tutup &&
                values.tanggal_tutup < values.tanggal_buka
            ) {
                errors.tanggal_tutup =
                    'Tanggal tutup tidak boleh sebelum tanggal buka.';
            }

            if (
                values.kuota !== '' &&
                (!/^\d+$/.test(values.kuota) || Number(values.kuota) < 1)
            ) {
                errors.kuota = 'Quota harus berupa angka minimal 1.';
            }

            if (Object.keys(errors).length) {
                applyFieldErrors(form, errors);
                return;
            }

            var payload = {
                judul: values.judul,
                deskripsi: values.deskripsi,
                kategori_id: Number(values.kategori_id),
                tanggal_buka: values.tanggal_buka,
                tanggal_tutup: values.tanggal_tutup
            };

            if (values.kuota !== '') {
                payload.kuota = Number(values.kuota);
            }

            var submit = byId('create-submit');
            setButtonLoading(submit, true, 'Memproses...');

            try {
                var response = await api('/lomba', {
                    method: 'POST',
                    body: payload
                });

                toast(
                    response.message || 'Lomba berhasil dibuat!',
                    'success'
                );

                window.setTimeout(function () {
                    window.location.href = '/my-competitions';
                }, 700);
            } catch (error) {
                if (
                    error.status === 422 &&
                    error.payload &&
                    error.payload.errors
                ) {
                    applyFieldErrors(
                        form,
                        flattenErrors(error.payload.errors)
                    );
                    toast('Periksa kembali data yang diisi.', 'error');
                } else {
                    showFormAlert(error.message || 'Gagal membuat lomba.');
                    toast(
                        error.message || 'Gagal membuat lomba.',
                        'error'
                    );
                }

                setButtonLoading(
                    submit,
                    false,
                    null,
                    '+ Create New Competition'
                );
            }
        });
    }

    /* --------------------------------------------------------
       Competition detail
       -------------------------------------------------------- */

    function detailHtml(lomba) {
        var organizer = organizerName(lomba);
        var poster = lomba.gambar
            ? '<img src="' +
              escapeHtml(lomba.gambar) +
              '" alt="' +
              escapeHtml(lomba.judul || 'Poster lomba') +
              '">'
            : '<div class="thumb-placeholder detail-placeholder">' +
              icons.trophy +
              '</div>';
        var category =
            lomba.kategori && lomba.kategori.nama
                ? '<span class="badge badge-orange">' +
                  escapeHtml(lomba.kategori.nama) +
                  '</span>'
                : '';
        var description = escapeHtml(
            lomba.deskripsi || 'Tidak ada deskripsi.'
        ).replace(/\n/g, '<br>');
        var quota =
            lomba.kuota === null || lomba.kuota === undefined
                ? 'Unlimited'
                : escapeHtml(lomba.kuota);
        var remaining =
            lomba.sisa_kuota === null || lomba.sisa_kuota === undefined
                ? 'Unlimited'
                : escapeHtml(lomba.sisa_kuota);

        return (
            '<div class="detail-grid">' +
            '<div class="detail-poster">' +
            poster +
            '</div>' +
            '<div class="detail-body">' +
            '<a class="back-link" href="/">' +
            icons.arrowLeft +
            '<span>Back to Explore</span>' +
            '</a>' +
            '<h1 class="detail-title">' +
            escapeHtml(lomba.judul || 'Tanpa Judul') +
            '</h1>' +
            '<div class="detail-org">' +
            '<span class="avatar avatar-lg">' +
            escapeHtml(initials(organizer)) +
            '</span>' +
            '<div>' +
            '<span class="detail-org-label">Penyelenggara</span>' +
            '<span class="detail-org-name">' +
            escapeHtml(organizer) +
            '</span>' +
            '</div>' +
            '</div>' +
            '<div class="badges">' +
            category +
            statusBadge(lomba.status) +
            '</div>' +
            '<p class="detail-desc">' +
            description +
            '</p>' +
            '<div class="info-grid">' +
            '<div class="info-item"><span class="info-label">Open</span><span class="info-value">' +
            formatDate(lomba.tanggal_buka) +
            '</span></div>' +
            '<div class="info-item"><span class="info-label">Close</span><span class="info-value">' +
            formatDate(lomba.tanggal_tutup) +
            '</span></div>' +
            '<div class="info-item"><span class="info-label">Quota</span><span class="info-value">' +
            quota +
            '</span></div>' +
            '<div class="info-item"><span class="info-label">Sisa Kuota</span><span class="info-value">' +
            remaining +
            '</span></div>' +
            '</div>' +
            '<div class="detail-actions">' +
            '<button type="button" class="btn btn-primary btn-register" id="register-btn">Daftar Sekarang</button>' +
            '<span class="register-note" id="register-note"></span>' +
            '</div>' +
            '</div>' +
            '</div>'
        );
    }

    async function bindRegisterButton(lomba) {
        var button = byId('register-btn');
        var note = byId('register-note');

        if (!button) {
            return;
        }

        var user = getUser();
        var isOwner =
            user &&
            lomba.pemosting &&
            String(lomba.pemosting.id) === String(user.id);

        if (isOwner) {
            button.disabled = true;
            button.textContent = 'Lomba Anda';

            if (note) {
                note.textContent =
                    'Anda adalah penyelenggara lomba ini.';
            }

            return;
        }

        if (lomba.status !== 'terbit') {
            button.disabled = true;
            button.textContent =
                lomba.status === 'ditutup'
                    ? 'Pendaftaran Ditutup'
                    : 'Belum Terbit';

            if (note) {
                note.textContent =
                    'Pendaftaran hanya tersedia untuk lomba yang sedang dibuka.';
            }

            return;
        }

        try {
            var response = await api('/pendaftaran');
            var registrations = Array.isArray(response.data)
                ? response.data
                : [];
            var existing = registrations.find(function (registration) {
                return (
                    registration &&
                    registration.status === 'terdaftar' &&
                    registration.lomba &&
                    String(registration.lomba.id) === String(lomba.id)
                );
            });

            if (existing) {
                button.disabled = true;
                button.textContent = 'Sudah Terdaftar';

                if (note) {
                    note.textContent =
                        'Anda sudah terdaftar pada lomba ini.';
                }

                return;
            }
        } catch (error) {
            // If the registration lookup fails, the user can still try to register.
        }

        button.addEventListener('click', async function () {
            var idleText = button.textContent;
            setButtonLoading(button, true, 'Mendaftar...');

            try {
                var response = await api(
                    '/lomba/' +
                        encodeURIComponent(lomba.id) +
                        '/pendaftaran',
                    { method: 'POST', body: {} }
                );

                button.disabled = true;
                button.textContent = 'Sudah Terdaftar';

                if (note) {
                    note.textContent =
                        'Pendaftaran berhasil. Sampai jumpa di lomba!';
                }

                toast(
                    response.message || 'Pendaftaran berhasil!',
                    'success'
                );
            } catch (error) {
                setButtonLoading(button, false, null, idleText);
                toast(error.message || 'Gagal mendaftar.', 'error');
            }
        });
    }

    async function initDetail() {
        var root = byId('detail-root');

        if (!root) {
            return;
        }

        if (!getToken()) {
            root.innerHTML = authStateHtml(
                'Masuk untuk melihat detail lomba',
                'Silakan masuk terlebih dahulu untuk membuka detail kompetisi.',
                'Sign In',
                'login'
            );
            return;
        }

        var id =
            document.body.dataset.lombaId ||
            window.location.pathname.split('/').filter(Boolean).pop();

        if (!id) {
            root.innerHTML = emptyStateHtml(
                'Lomba tidak ditemukan',
                'Tautan lomba tidak valid.'
            );
            return;
        }

        root.innerHTML = detailSkeletonHtml();

        try {
            var response = await api(
                '/lomba/' + encodeURIComponent(id)
            );
            var lomba = response.data;

            if (!lomba) {
                root.innerHTML = emptyStateHtml(
                    'Lomba tidak ditemukan',
                    'Data lomba tidak tersedia.'
                );
                return;
            }

            root.innerHTML = detailHtml(lomba);
            bindRegisterButton(lomba);
        } catch (error) {
            if (error.status === 403 || error.status === 404) {
                root.innerHTML = emptyStateHtml(
                    'Lomba tidak dapat ditampilkan',
                    'Lomba ini belum terbit atau bukan milik Anda.'
                );
                return;
            }

            if (error.status === 401) {
                root.innerHTML = authStateHtml(
                    'Sesi berakhir',
                    'Silakan masuk kembali untuk membuka detail lomba.',
                    'Sign In',
                    'login'
                );
                return;
            }

            root.innerHTML = emptyStateHtml(
                'Gagal memuat lomba',
                error.message || 'Silakan coba lagi.'
            );
        }
    }

    /* --------------------------------------------------------
       Date inputs (show native picker with a friendly placeholder)
       -------------------------------------------------------- */

    function initDateInputs() {
        document.querySelectorAll('.date-input').forEach(function (input) {
            input.addEventListener('focus', function () {
                if (input.type !== 'date') {
                    input.type = 'date';
                }
            });

            input.addEventListener('blur', function () {
                if (!input.value) {
                    input.type = 'text';
                }
            });

            input.addEventListener('change', function () {
                if (input.value) {
                    input.type = 'date';
                }
            });
        });
    }

    /* --------------------------------------------------------
       Boot
       -------------------------------------------------------- */

    function boot() {
        initThemeToggle();
        renderAuth();
        initSearch();
        initAuthModal();
        initNotifications();
        initDateInputs();

        var logout = byId('nav-logout');

        if (logout) {
            logout.addEventListener('click', handleLogout);
        }

        var page = document.body.dataset.page || 'explore';

        if (page === 'explore') {
            initExplore();
        } else if (page === 'my') {
            initMyCompetitions();
        } else if (page === 'history') {
            initHistory();
        } else if (page === 'create') {
            initCreate();
        } else if (page === 'detail') {
            initDetail();
        }
    }

    document.addEventListener('DOMContentLoaded', boot);
})();
