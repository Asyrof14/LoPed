import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function AuthPage({ mode = 'login' }) {
  const isRegister = mode === 'register';
  const navigate = useNavigate();
  const { login, register, authNotice, clearAuthNotice } = useAuth();

  const [nama, setNama] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [passwordConfirmation, setPasswordConfirmation] = useState('');

  const [submitting, setSubmitting] = useState(false);
  const [fieldErrors, setFieldErrors] = useState({});
  const [generalError, setGeneralError] = useState(null);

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

  const fillDemoUser = (demoEmail) => {
    setEmail(demoEmail);
    setPassword('password123');
    setFieldErrors({});
    setGeneralError(null);
  };

  return (
    <main className="mx-auto max-w-[560px] px-5 pb-20 pt-10 sm:px-8 lg:pt-14">
      <div className="text-center">
        <h1 className="font-display text-4xl font-semibold text-black sm:text-5xl">
          {isRegister ? 'Sign Up' : 'Sign In'}
        </h1>
        <p className="mt-2 text-base text-[#4f4f4f]">
          {isRegister
            ? 'Buat akun baru untuk mengikuti dan membuat lomba di LoPed'
            : 'Masuk ke akun LoPed kamu'}
        </p>
      </div>

      <form onSubmit={handleSubmit} className="mt-8 space-y-5">
        {authNotice && (
          <div className="rounded-2xl border border-amber-300 bg-amber-50 px-5 py-3.5 text-sm text-amber-900">
            {authNotice}
          </div>
        )}

        {generalError && (
          <div className="rounded-2xl border border-red-200 bg-red-50 px-5 py-3.5 text-sm text-red-700">
            {generalError}
          </div>
        )}

        {isRegister && (
          <div>
            <label className="mb-2 block pl-4 text-base font-medium text-black">
              Name
            </label>
            <input
              type="text"
              value={nama}
              onChange={(e) => setNama(e.target.value)}
              placeholder="Nama Lengkap"
              required
              className="h-14 w-full rounded-full border border-black px-6 text-base text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50"
            />
            {fieldErrors.nama && (
              <p className="mt-1.5 pl-4 text-sm text-red-600">
                {fieldErrors.nama}
              </p>
            )}
          </div>
        )}

        <div>
          <label className="mb-2 block pl-4 text-base font-medium text-black">
            Email
          </label>
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder="nama@email.com"
            required
            className="h-14 w-full rounded-full border border-black px-6 text-base text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50"
          />
          {fieldErrors.email && (
            <p className="mt-1.5 pl-4 text-sm text-red-600">
              {fieldErrors.email}
            </p>
          )}
        </div>

        <div>
          <label className="mb-2 block pl-4 text-base font-medium text-black">
            Password
          </label>
          <input
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Minimal 8 karakter"
            required
            className="h-14 w-full rounded-full border border-black px-6 text-base text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50"
          />
          {fieldErrors.password && (
            <p className="mt-1.5 pl-4 text-sm text-red-600">
              {fieldErrors.password}
            </p>
          )}
        </div>

        {isRegister && (
          <div>
            <label className="mb-2 block pl-4 text-base font-medium text-black">
              Confirm Password
            </label>
            <input
              type="password"
              value={passwordConfirmation}
              onChange={(e) => setPasswordConfirmation(e.target.value)}
              placeholder="Ulangi password"
              required
              className="h-14 w-full rounded-full border border-black px-6 text-base text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50"
            />
          </div>
        )}

        <button
          type="submit"
          disabled={submitting}
          className="h-14 w-full cursor-pointer rounded-full bg-[#fab34a] text-lg font-semibold text-black transition hover:bg-[#e59d32] disabled:cursor-not-allowed disabled:opacity-60"
        >
          {submitting ? 'Memproses...' : isRegister ? 'Sign Up' : 'Sign In'}
        </button>

        <p className="text-center text-sm text-[#4f4f4f]">
          {isRegister ? 'Sudah punya akun? ' : 'Belum punya akun? '}
          <Link
            to={isRegister ? '/login' : '/register'}
            className="font-semibold text-black underline decoration-[#fab34a] decoration-2 underline-offset-4"
          >
            {isRegister ? 'Sign In' : 'Sign Up'}
          </Link>
        </p>

        {!isRegister && (
          <div className="mt-6 rounded-2xl bg-[#ebebeb]/70 p-4 text-xs text-[#4f4f4f]">
            <p className="font-medium text-black">
              Akun uji seeder backend (password: <code>password123</code>):
            </p>
            <div className="mt-2 flex flex-wrap gap-2">
              {['user1@lomba.test', 'user2@lomba.test', 'user3@lomba.test'].map(
                (demo) => (
                  <button
                    key={demo}
                    type="button"
                    onClick={() => fillDemoUser(demo)}
                    className="cursor-pointer rounded-full bg-white px-3 py-1 font-medium text-black shadow-xs transition hover:bg-[#fab34a]"
                  >
                    {demo}
                  </button>
                ),
              )}
            </div>
          </div>
        )}
      </form>
    </main>
  );
}
