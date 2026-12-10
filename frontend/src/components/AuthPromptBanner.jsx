import { Link } from 'react-router-dom';

export default function AuthPromptBanner({
  title = 'Masuk untuk mengakses LoPed',
  description = 'API LoPed memerlukan autentikasi akun. Silakan Sign In atau buat akun baru untuk menjelajahi, membuat, dan mendaftar lomba.',
}) {
  return (
    <div className="mx-auto mt-10 max-w-xl rounded-3xl border border-black/15 bg-white p-8 text-center shadow-sm">
      <h2 className="font-display text-2xl font-semibold text-black">{title}</h2>
      <p className="mt-3 text-sm leading-relaxed text-[#4f4f4f]">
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
          className="rounded-full bg-[#d9d9d9] px-8 py-3 text-sm font-medium text-black transition hover:bg-[#c8c8c8]"
        >
          Sign Up
        </Link>
      </div>
    </div>
  );
}
