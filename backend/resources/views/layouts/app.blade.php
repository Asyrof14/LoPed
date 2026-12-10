<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#ffffff">
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <title>@yield('title', 'LoPed — Search and WIN your Competition')</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="{{ asset('assets/css/loped.css') }}">
</head>
<body data-page="@yield('page', 'explore')" @yield('body-attributes')>
    @php
        $exploreActive = request()->routeIs('explore') || request()->routeIs('competitions.show');
        $myCompetitionActive = request()->routeIs('my-competitions') || request()->routeIs('competitions.create');
        $historyActive = request()->routeIs('history');
    @endphp

    <header class="site-header">
        <div class="container navbar">
            <div class="nav-left">
                <a href="{{ route('explore') }}" class="brand" aria-label="LoPed home">LOPED</a>

                <nav class="nav-links" aria-label="Main navigation">
                    <a href="{{ route('explore') }}" class="nav-link {{ $exploreActive ? 'active' : '' }}">Explore</a>
                    <a href="{{ route('my-competitions') }}" class="nav-link {{ $myCompetitionActive ? 'active' : '' }}">My Competition</a>
                    <a href="{{ route('history') }}" class="nav-link {{ $historyActive ? 'active' : '' }}">History</a>
                </nav>
            </div>

            <div class="nav-right">
                <form class="search-form" id="nav-search-form" role="search">
                    <span class="search-icon" aria-hidden="true">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="11" cy="11" r="7"></circle>
                            <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                        </svg>
                    </span>
                    <input
                        type="search"
                        id="nav-search-input"
                        class="search-input"
                        placeholder="Search Competition..."
                        aria-label="Search Competition..."
                        autocomplete="off"
                    >
                </form>

                <div class="nav-auth" id="nav-auth">
                    <div class="nav-auth-guest" id="nav-auth-guest">
                        <button type="button" class="btn btn-text" data-auth-open="login">Sign In</button>
                        <button type="button" class="btn btn-soft btn-signup" data-auth-open="register">Sign Up</button>
                    </div>

                    <div class="nav-auth-user hidden" id="nav-auth-user">
                        <span class="nav-avatar" id="nav-avatar">L</span>
                        <span class="nav-user-name" id="nav-user-name">User</span>
                        <button type="button" class="btn-logout" id="nav-logout">Logout</button>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <main class="site-main">
        @yield('content')
    </main>

    {{-- Authentication modal --}}
    <div class="modal" id="auth-modal" hidden aria-hidden="true">
        <div class="modal-backdrop" data-auth-close></div>

        <div class="modal-card" role="dialog" aria-modal="true" aria-labelledby="auth-modal-title">
            <button type="button" class="modal-close" data-auth-close aria-label="Close">&times;</button>

            <h2 class="modal-title" id="auth-modal-title">Sign In</h2>
            <p class="modal-sub" id="auth-modal-sub">Masuk untuk menjelajahi dan mengikuti lomba.</p>

            <div class="modal-error" id="auth-error" hidden></div>

            <form class="auth-form" id="login-form" novalidate>
                <div class="form-group">
                    <label class="form-label" for="login-email">Email</label>
                    <input class="form-input" id="login-email" name="email" type="email" placeholder="you@email.com" autocomplete="email" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="login-password">Password</label>
                    <input class="form-input" id="login-password" name="password" type="password" placeholder="••••••••" autocomplete="current-password" required>
                </div>

                <button type="submit" class="btn btn-primary btn-block" id="login-submit">Sign In</button>

                <p class="modal-switch">
                    Belum punya akun?
                    <button type="button" class="link-btn" data-auth-switch="register">Sign Up</button>
                </p>
            </form>

            <form class="auth-form hidden" id="register-form" novalidate>
                <div class="form-group">
                    <label class="form-label" for="register-nama">Name</label>
                    <input class="form-input" id="register-nama" name="nama" type="text" placeholder="Your full name" autocomplete="name" maxlength="100" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="register-email">Email</label>
                    <input class="form-input" id="register-email" name="email" type="email" placeholder="you@email.com" autocomplete="email" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="register-password">Password</label>
                    <input class="form-input" id="register-password" name="password" type="password" placeholder="Minimal 8 karakter" autocomplete="new-password" minlength="8" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="register-password-confirmation">Confirm Password</label>
                    <input class="form-input" id="register-password-confirmation" name="password_confirmation" type="password" placeholder="Ulangi kata sandi" autocomplete="new-password" minlength="8" required>
                </div>

                <button type="submit" class="btn btn-primary btn-block" id="register-submit">Sign Up</button>

                <p class="modal-switch">
                    Sudah punya akun?
                    <button type="button" class="link-btn" data-auth-switch="login">Sign In</button>
                </p>
            </form>
        </div>
    </div>

    <div class="toast-stack" id="toast-stack" aria-live="polite" aria-atomic="false"></div>

    <script src="{{ asset('assets/js/loped.js') }}" defer></script>
</body>
</html>
