import { useEffect, useMemo, useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

function getPasswordStrength(password) {
  if (!password) {
    return { score: 0, label: '', barClass: 'bg-transparent', width: '0%' };
  }

  let score = 0;
  if (password.length >= 8) score += 1;
  if (/[a-z]/.test(password) && /[A-Z]/.test(password)) score += 1;
  if (/\d/.test(password)) score += 1;
  if (/[^A-Za-z0-9]/.test(password)) score += 1;

  if (password.length > 0 && password.length < 8) {
    return {
      score: 1,
      label: 'Terlalu pendek',
      barClass: 'bg-red-400',
      width: '20%',
    };
  }

  const levels = {
    1: { label: 'Lemah', barClass: 'bg-orange-400', width: '35%' },
    2: { label: 'Cukup', barClass: 'bg-amber-400', width: '60%' },
    3: { label: 'Kuat', barClass: 'bg-lime-500', width: '82%' },
    4: { label: 'Sangat kuat', barClass: 'bg-emerald-500', width: '100%' },
  };

  return { score, ...(levels[score] || levels[1]) };
}

function EyeIcon({ off = false }) {
  if (off) {
    return (
      <svg
        aria-hidden="true"
        xmlns="http://www.w3.org/2000/svg"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.8"
        className="h-5 w-5"
      >
        <path
          strokeLinecap="round"
          strokeLinejoin="round"
          d="M3 3l18 18M10.58 10.58a2 2 0 102.83 2.83M9.88 5.09A9.77 9.77 0 0112 4.86c5 0 9.27 3.11 11 7.5a11.83 11.83 0 01-4.13 5.19M6.61 6.61A11.82 11.82 0 001 12.36c1.73 4.39 6 7.5 11 7.5a9.77 9.77 0 005.12-1.45"
        />
      </svg>
    );
  }

  return (
    <svg
      aria-hidden="true"
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.8"
      className="h-5 w-5"
    >
      <path
        strokeLinecap="round"
        strokeLinejoin="round"
        d="M2.06 12.36a1 1 0 010-.72C3.8 7.25 8.07 4.14 13.06 4.14s9.27 3.11 11 7.5a1 1 0 010 .72c-1.73 4.39-6 7.5-11 7.5s-9.26-3.11-11-7.5z"
      />
      <circle cx="13.06" cy="12.36" r="2.75" />
    </svg>
  );
}

export default function AuthPage({ mode = 'login' }) {
  const navigate = useNavigate();
  const location = useLocation();
  const { login, register, authNotice, clearAuthNotice } = useAuth();

  const [activeMode, setActiveMode] = useState(mode);
  const isRegister = activeMode === 'register';

  const [nama, setNama] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [passwordConfirmation, setPasswordConfirmation] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);

  const [submitting, setSubmitting] = useState(false);
  const [fieldErrors, setFieldErrors] = useState({});
  const [generalError, setGeneralError] = useState(null);

  const passwordStrength = useMemo(
    () => getPasswordStrength(password),
    [password],
  );

  useEffect(() => {
    // Keep internal mode in sync when route changes externally.
    const pathMode = location.pathname === '/register' ? 'register' : 'login';
    setActiveMode((prev) => (prev === pathMode ? prev : pathMode));
  }, [location.pathname]);

  useEffect(() => {
    const prefill = location.state?.prefill;
    if (!prefill) return;

    if (prefill.email) setEmail(prefill.email);
    if (prefill.password) setPassword(prefill.password);
    setFieldErrors({});
    setGeneralError(null);

    // Clear one-time prefill state so it doesn't re-apply on refresh/back.
    navigate(location.pathname, { replace: true, state: null });
  }, [location.pathname, location.state, navigate]);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSubmitting(true);
    setFieldErrors({});
    setGeneralError(null);
    clearAuthNotice();

    try {
      if (isRegister) {
        await register({
          nama: nama.trim(),
          email: email.trim(),
          password,
          password_confirmation: passwordConfirmation,
        });
      } else {
        await login({
          email: email.trim(),
          password,
        });
      }
      navigate('/');
    } catch (err) {
      setFieldErrors(err.fieldErrors || {});
      setGeneralError(err.message || 'Autentikasi gagal.');
    } finally {
      setSubmitting(false);
    }
  };

  const switchMode = (nextMode) => {
    if ((nextMode === 'register') === isRegister) return;
    setFieldErrors({});
    setGeneralError(null);
    clearAuthNotice();
    setActiveMode(nextMode);
    const nextPath = nextMode === 'register' ? '/register' : '/login';
    // Update URL without triggering a route remount so the tab indicator animates smoothly.
    window.history.replaceState(window.history.state, '', nextPath);
  };

  const fillDemoUser = (demoEmail) => {
    const prefill = { email: demoEmail, password: 'password123' };
    setFieldErrors({});
    setGeneralError(null);
    setPasswordConfirmation('');

    if (isRegister) {
      setActiveMode('login');
      window.history.replaceState(window.history.state, '', '/login');
    }

    setEmail(prefill.email);
    setPassword(prefill.password);
  };

  const inputClass =
    'h-14 w-full rounded-full border border-black/10 bg-white/70 px-6 text-[15px] text-slate-900 placeholder:text-slate-400 shadow-[inset_0_1px_0_rgba(255,255,255,0.9)] transition duration-200 focus:border-[#F59E0B] focus:outline-none focus:ring-4 focus:ring-[#F59E0B]/15 dark:border-white/10 dark:bg-slate-900/50 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-[#F59E0B] dark:focus:ring-[#F59E0B]/20';

  const labelClass =
    'mb-2 block pl-4 text-sm font-medium text-slate-700 dark:text-slate-200';

  return (
    <main className="relative isolate overflow-hidden px-5 pb-20 pt-10 sm:px-8 lg:pt-16">
      {/* Ambient background orbs */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-0 -z-10 overflow-hidden"
      >
        <div
          className="absolute -top-24 -left-20 h-72 w-72 rounded-full bg-[radial-gradient(circle_at_30%_30%,rgba(253,186,72,0.75),rgba(245,158,11,0.18)_60%,transparent_72%)] blur-2xl"
          style={{ animation: 'auth-orb-float 9s ease-in-out infinite' }}
        />
        <div
          className="absolute top-24 -right-16 h-80 w-80 rounded-full bg-[radial-gradient(circle_at_70%_30%,rgba(251,191,36,0.65),rgba(249,115,22,0.12)_58%,transparent_74%)] blur-2xl"
          style={{ animation: 'auth-orb-float-alt 11s ease-in-out infinite' }}
        />
        <div
          className="absolute -bottom-28 left-1/2 h-72 w-72 -translate-x-1/2 rounded-full bg-[radial-gradient(circle_at_50%_40%,rgba(245,158,11,0.45),rgba(245,158,11,0.06)_62%,transparent_75%)] blur-3xl"
          style={{ animation: 'auth-orb-float 13s ease-in-out infinite' }}
        />
      </div>

      <div className="mx-auto flex w-full max-w-[560px] justify-center">
        <div
          className="relative w-full rounded-[24px] border border-white/70 bg-white/72 p-6 shadow-[0_20px_60px_-20px_rgba(245,158,11,0.35),0_8px_24px_-12px_rgba(15,23,42,0.18)] backdrop-blur-[16px] sm:p-8 dark:border-white/10 dark:bg-slate-800/72 dark:shadow-[0_24px_70px_-24px_rgba(0,0,0,0.65),0_0_0_1px_rgba(245,158,11,0.08)]"
          style={{ animation: 'auth-fade-up 0.55s cubic-bezier(0.22, 1, 0.36, 1) both' }}
        >
          {/* Top glow line */}
          <div
            aria-hidden="true"
            className="pointer-events-none absolute inset-x-10 -top-px h-px bg-gradient-to-r from-transparent via-[#F59E0B]/80 to-transparent"
          />

          <div className="text-center">
            <span className="inline-flex items-center gap-2 rounded-full border border-[#F59E0B]/25 bg-[#F59E0B]/10 px-3 py-1 text-[11px] font-semibold tracking-[0.22em] text-[#B45309] dark:border-[#F59E0B]/30 dark:bg-[#F59E0B]/10 dark:text-[#FCD34D]">
              <span className="h-1.5 w-1.5 rounded-full bg-[#F59E0B]" />
              LOPED
            </span>
            <h1 className="mt-5 font-display text-4xl font-semibold tracking-tight text-slate-900 sm:text-[2.75rem] dark:text-white">
              {isRegister ? 'Create Account' : 'Welcome Back'}
            </h1>
            <p className="mx-auto mt-3 max-w-sm text-[15px] leading-relaxed text-slate-600 dark:text-slate-300/90">
              {isRegister
                ? 'Buat akun baru untuk mengikuti dan membuat lomba di LoPed.'
                : 'Masuk ke akun LoPed kamu dan lanjutkan perjalanan lombamu.'}
            </p>
          </div>

          {/* Segmented tab switcher */}
          <div className="mt-8">
            <div className="relative grid grid-cols-2 rounded-full bg-slate-900/[0.04] p-1 ring-1 ring-black/5 dark:bg-white/[0.06] dark:ring-white/10">
              <span
                aria-hidden="true"
                className={`absolute top-1 bottom-1 left-1 w-[calc(50%-0.25rem)] rounded-full bg-white shadow-[0_6px_18px_-8px_rgba(245,158,11,0.7),0_1px_2px_rgba(15,23,42,0.12)] ring-1 ring-[#F59E0B]/20 transition-transform duration-300 ease-[cubic-bezier(0.22,1,0.36,1)] dark:bg-slate-700 dark:shadow-[0_8px_20px_-10px_rgba(0,0,0,0.8)] dark:ring-[#F59E0B]/25 ${
                  isRegister ? 'translate-x-full' : 'translate-x-0'
                }`}
              />
              <button
                type="button"
                onClick={() => switchMode('login')}
                className={`relative z-10 h-11 rounded-full text-sm font-semibold transition-colors duration-200 ${
                  !isRegister
                    ? 'text-slate-900 dark:text-white'
                    : 'text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200'
                }`}
              >
                Sign In
              </button>
              <button
                type="button"
                onClick={() => switchMode('register')}
                className={`relative z-10 h-11 rounded-full text-sm font-semibold transition-colors duration-200 ${
                  isRegister
                    ? 'text-slate-900 dark:text-white'
                    : 'text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200'
                }`}
              >
                Sign Up
              </button>
            </div>
          </div>

          <form onSubmit={handleSubmit} className="mt-7 space-y-5">
            {authNotice && (
              <div className="rounded-2xl border border-amber-300/70 bg-amber-50/90 px-5 py-3.5 text-sm text-amber-900 dark:border-amber-500/30 dark:bg-amber-500/10 dark:text-amber-200">
                {authNotice}
              </div>
            )}

            {generalError && (
              <div className="rounded-2xl border border-red-200 bg-red-50/90 px-5 py-3.5 text-sm text-red-700 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-300">
                {generalError}
              </div>
            )}

            {isRegister && (
              <div>
                <label className={labelClass} htmlFor="auth-name">
                  Nama Lengkap
                </label>
                <input
                  id="auth-name"
                  type="text"
                  value={nama}
                  onChange={(e) => setNama(e.target.value)}
                  placeholder="Nama lengkap kamu"
                  required
                  className={inputClass}
                  autoComplete="name"
                />
                {fieldErrors.nama && (
                  <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                    {fieldErrors.nama}
                  </p>
                )}
              </div>
            )}

            <div>
              <label className={labelClass} htmlFor="auth-email">
                Email
              </label>
              <input
                id="auth-email"
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="nama@email.com"
                required
                className={inputClass}
                autoComplete="email"
              />
              {fieldErrors.email && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.email}
                </p>
              )}
            </div>

            <div>
              <label className={labelClass} htmlFor="auth-password">
                Password
              </label>
              <div className="relative">
                <input
                  id="auth-password"
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Minimal 8 karakter"
                  required
                  className={`${inputClass} pr-12`}
                  autoComplete={isRegister ? 'new-password' : 'current-password'}
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  className="absolute top-1/2 right-2 inline-flex h-10 w-10 -translate-y-1/2 items-center justify-center rounded-full text-slate-400 transition hover:bg-[#F59E0B]/10 hover:text-[#D97706] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#F59E0B]/50 dark:text-slate-400 dark:hover:text-[#FBBF24]"
                  aria-label={showPassword ? 'Sembunyikan password' : 'Tampilkan password'}
                  aria-pressed={showPassword}
                >
                  <EyeIcon off={showPassword} />
                </button>
              </div>

              {isRegister && password.length > 0 && (
                <div className="mt-3 px-2">
                  <div className="flex items-center justify-between gap-3">
                    <div className="h-1.5 flex-1 overflow-hidden rounded-full bg-slate-200/80 dark:bg-slate-700">
                      <div
                        className={`h-full rounded-full transition-all duration-300 ${passwordStrength.barClass}`}
                        style={{ width: passwordStrength.width }}
                      />
                    </div>
                    <span className="min-w-[72px] text-right text-[11px] font-medium text-slate-500 dark:text-slate-400">
                      {passwordStrength.label}
                    </span>
                  </div>
                </div>
              )}

              {fieldErrors.password && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.password}
                </p>
              )}
            </div>

            {isRegister && (
              <div>
                <label className={labelClass} htmlFor="auth-password-confirmation">
                  Konfirmasi Password
                </label>
                <div className="relative">
                  <input
                    id="auth-password-confirmation"
                    type={showConfirmPassword ? 'text' : 'password'}
                    value={passwordConfirmation}
                    onChange={(e) => setPasswordConfirmation(e.target.value)}
                    placeholder="Ulangi password"
                    required
                    className={`${inputClass} pr-12`}
                    autoComplete="new-password"
                  />
                  <button
                    type="button"
                    onClick={() => setShowConfirmPassword((v) => !v)}
                    className="absolute top-1/2 right-2 inline-flex h-10 w-10 -translate-y-1/2 items-center justify-center rounded-full text-slate-400 transition hover:bg-[#F59E0B]/10 hover:text-[#D97706] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#F59E0B]/50 dark:text-slate-400 dark:hover:text-[#FBBF24]"
                    aria-label={
                      showConfirmPassword
                        ? 'Sembunyikan konfirmasi password'
                        : 'Tampilkan konfirmasi password'
                    }
                    aria-pressed={showConfirmPassword}
                  >
                    <EyeIcon off={showConfirmPassword} />
                  </button>
                </div>
              </div>
            )}

            <button
              type="submit"
              disabled={submitting}
              className="group relative mt-2 inline-flex h-14 w-full cursor-pointer items-center justify-center overflow-hidden rounded-full bg-[#F59E0B] px-6 text-base font-semibold text-slate-950 shadow-[0_10px_24px_-10px_rgba(245,158,11,0.85)] transition duration-200 hover:-translate-y-0.5 hover:bg-[#f6a81a] hover:shadow-[0_16px_30px_-12px_rgba(245,158,11,0.9)] focus:outline-none focus-visible:ring-4 focus-visible:ring-[#F59E0B]/25 active:translate-y-0 disabled:cursor-not-allowed disabled:opacity-60 disabled:hover:translate-y-0 disabled:hover:shadow-[0_10px_24px_-10px_rgba(245,158,11,0.85)]"
            >
              <span className="relative z-10">
                {submitting ? 'Memproses...' : isRegister ? 'Buat Akun' : 'Masuk'}
              </span>
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-0 -translate-x-full bg-gradient-to-r from-transparent via-white/25 to-transparent transition-transform duration-700 group-hover:translate-x-full"
              />
            </button>

            <p className="pt-1 text-center text-sm text-slate-600 dark:text-slate-300/90">
              {isRegister ? 'Sudah punya akun? ' : 'Belum punya akun? '}
              <Link
                to={isRegister ? '/login' : '/register'}
                className="font-semibold text-[#B45309] underline decoration-[#F59E0B]/60 decoration-2 underline-offset-4 transition hover:text-[#92400E] dark:text-[#FBBF24] dark:hover:text-[#FCD34D]"
              >
                {isRegister ? 'Masuk di sini' : 'Daftar sekarang'}
              </Link>
            </p>

            <div className="mt-2 rounded-2xl border border-[#F59E0B]/15 bg-amber-50/50 p-4 dark:border-white/10 dark:bg-white/[0.03]">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-sm font-medium text-slate-800 dark:text-slate-100">
                    Akun uji seeder
                  </p>
                  <p className="mt-0.5 text-xs text-slate-500 dark:text-slate-400">
                    Klik untuk isi otomatis{' '}
                    <span className="font-medium text-slate-600 dark:text-slate-300">
                      (password: password123)
                    </span>
                  </p>
                </div>
                <span className="rounded-full bg-[#F59E0B]/10 px-2.5 py-1 text-[10px] font-semibold tracking-wide text-[#B45309] dark:text-[#FCD34D]">
                  DEMO
                </span>
              </div>
              <div className="mt-3 flex flex-wrap gap-2">
                {['user1@lomba.test', 'user2@lomba.test', 'user3@lomba.test'].map(
                  (demo) => (
                    <button
                      key={demo}
                      type="button"
                      onClick={() => fillDemoUser(demo)}
                      className="group/demo inline-flex cursor-pointer items-center gap-2 rounded-full border border-black/5 bg-white/80 px-3 py-1.5 text-xs font-medium text-slate-700 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-[#F59E0B]/40 hover:bg-[#F59E0B] hover:text-slate-950 hover:shadow-[0_8px_18px_-10px_rgba(245,158,11,0.9)] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#F59E0B]/40 dark:border-white/10 dark:bg-slate-900/50 dark:text-slate-200 dark:hover:bg-[#F59E0B] dark:hover:text-slate-950"
                      title="Isi email & password otomatis"
                    >
                      <span className="h-1.5 w-1.5 rounded-full bg-[#F59E0B] transition group-hover/demo:bg-slate-900/60" />
                      {demo}
                    </button>
                  ),
                )}
              </div>
            </div>
          </form>
        </div>
      </div>
    </main>
  );
}
