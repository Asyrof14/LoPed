import { Link } from 'react-router-dom';

export default function AuthPromptBanner({
  title = 'Masuk untuk mengakses LoPed',
  description = 'API LoPed memerlukan autentikasi akun. Silakan Sign In atau buat akun baru untuk menjelajahi, membuat, dan mendaftar lomba.',
}) {
  return (
    <div className="mx-auto mt-10 max-w-xl rounded-3xl border border-black/15 bg-white p-8 text-center shadow-sm dark:border-white/15 dark:bg-[#1b1d21]">
      <h2 className="font-display text-2xl font-semibold text-black dark:text-white">
        {title}
      </h2>
      <p className="mt-3 text-sm leading-relaxed text-[#4f4f4f] dark:text-[#b0b5bf]">
        {description}
      </p>
      <div className="mt-6 flex flex-wrap items-center justify-center gap-3">
        <Link
          to="/login"
          className="rounded-full bg-[#fab34a] px-8 py-3 text-sm font-semibold text-black transition hover:bg-[#e59d32]"
        >
          Sign In
        </Link>
        <Link
          to="/register"
          className="rounded-full bg-[#d9d9d9] px-8 py-3 text-sm font-medium text-black transition hover:bg-[#c8c8c8] dark:bg-[#2f333b] dark:text-white dark:hover:bg-[#3c414b]"
        >
          Sign Up
        </Link>
      </div>
    </div>
  );
}
