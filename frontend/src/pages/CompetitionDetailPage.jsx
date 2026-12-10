import { useCallback, useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Edit3, Trash2, Users } from 'lucide-react';
import AuthPromptBanner from '../components/AuthPromptBanner';
import { useAuth } from '../context/AuthContext';
import { lopedApi } from '../api/lopedApi';
import {
  formatDateDisplay,
  getStatusLabel,
  isCompetitionOutsideSchedule,
} from '../utils/formatters';

export default function CompetitionDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { isAuthenticated, user } = useAuth();

  const [lomba, setLomba] = useState(null);
  const [registrations, setRegistrations] = useState([]);
  const [isRegistered, setIsRegistered] = useState(false);
  const [catatan, setCatatan] = useState('');

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [actionMsg, setActionMsg] = useState(null);
  const [actionError, setActionError] = useState(null);
  const [submitting, setSubmitting] = useState(false);

  const fetchDetail = useCallback(async () => {
    if (!isAuthenticated || !id) return;
    setLoading(true);
    setError(null);
    try {
      const detail = await lopedApi.getCompetition(id);
      setLomba(detail);

      const regs = await lopedApi.getRegistrations({ lomba_id: id });
      setRegistrations(regs);
      const activeReg = regs.some(
        (r) => r.peserta?.id === user?.id && r.status === 'terdaftar',
      );
      setIsRegistered(activeReg);
    } catch (err) {
      setError(err.message || 'Gagal memuat detail lomba.');
    } finally {
      setLoading(false);
    }
  }, [isAuthenticated, id, user?.id]);

  useEffect(() => {
    fetchDetail();
  }, [fetchDetail]);

  const handleRegister = async (e) => {
    e.preventDefault();
    setSubmitting(true);
    setActionError(null);
    setActionMsg(null);
    try {
      await lopedApi.registerForCompetition(id, catatan);
      setCatatan('');
      setActionMsg('Pendaftaran lomba berhasil!');
      await fetchDetail();
    } catch (err) {
      setActionError(err.message || 'Gagal mendaftar lomba.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleKurasi = async (newStatus) => {
    setSubmitting(true);
    setActionError(null);
    setActionMsg(null);
    try {
      const updated = await lopedApi.curateCompetition(id, newStatus);
      setLomba(updated);
      setActionMsg(`Status lomba diubah menjadi "${getStatusLabel(newStatus)}".`);
    } catch (err) {
      setActionError(err.message || 'Gagal memperbarui status lomba.');
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async () => {
    if (!window.confirm('Yakin ingin menghapus lomba ini secara permanen?')) {
      return;
    }
    setSubmitting(true);
    setActionError(null);
    try {
      await lopedApi.deleteCompetition(id);
      navigate('/my-competitions');
    } catch (err) {
      setActionError(err.message || 'Gagal menghapus lomba.');
      setSubmitting(false);
    }
  };

  if (!isAuthenticated) {
    return (
      <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12">
        <AuthPromptBanner
          title="Masuk untuk melihat detail lomba"
          description="Silakan Sign In terlebih dahulu untuk melihat informasi lengkap dan mendaftar lomba ini."
        />
      </main>
    );
  }

  if (loading) {
    return (
      <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12">
        <div className="animate-pulse space-y-6">
          <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
            <div className="aspect-[16/9] rounded-xl bg-[#ebebeb]" />
            <div className="hidden aspect-[16/9] rounded-xl bg-[#ebebeb] md:block" />
            <div className="hidden aspect-[16/9] rounded-xl bg-[#ebebeb] md:block" />
          </div>
          <div className="mx-auto max-w-4xl space-y-4 pt-4">
            <div className="h-10 w-80 rounded bg-[#ebebeb]" />
            <div className="h-24 w-full rounded bg-[#ebebeb]" />
          </div>
        </div>
      </main>
    );
  }

  if (error || !lomba) {
    return (
      <main className="mx-auto max-w-[1000px] px-5 pb-20 pt-10 sm:px-8">
        <Link
          to="/"
          className="inline-flex items-center gap-2 text-sm text-[#4f4f4f] hover:text-black"
        >
          <ArrowLeft size={16} /> Back to Explore
        </Link>
        <div className="mt-6 rounded-2xl border border-red-200 bg-red-50 px-6 py-5 text-sm text-red-700">
          {error || 'Lomba tidak ditemukan.'}
        </div>
      </main>
    );
  }

  const isOwner = lomba.pemosting?.id != null && lomba.pemosting.id === user?.id;
  const isFull = lomba.sisa_kuota != null && lomba.sisa_kuota <= 0;
  const isClosed =
    lomba.status !== 'terbit' || isCompetitionOutsideSchedule(lomba);
  const canRegister = !isOwner && !isRegistered && !isFull && !isClosed;

  let registerLabel = 'Daftar Lomba';
  if (isRegistered) registerLabel = 'Sudah Terdaftar';
  else if (isClosed) registerLabel = 'Pendaftaran Ditutup';
  else if (isFull) registerLabel = 'Kuota Penuh';

  const gallery =
    Array.isArray(lomba.gambar) && lomba.gambar.length > 0 ? lomba.gambar : [];

  return (
    <main className="mx-auto max-w-[1440px] px-5 pb-24 pt-8 sm:px-8 lg:px-12">
      <div className="mb-6">
        <Link
          to="/"
          className="inline-flex items-center gap-2 text-sm font-medium text-[#4f4f4f] transition hover:text-black"
        >
          <ArrowLeft size={16} /> Back to Explore
        </Link>
      </div>

      {/* Poster Gallery */}
      {gallery.length > 0 ? (
        <div className="flex gap-5 overflow-x-auto pb-2">
          {gallery.map((src, idx) => (
            <div
              key={`${src}-${idx}`}
              className="aspect-[700/394] w-[85vw] shrink-0 overflow-hidden rounded-xl bg-[#d9d9d9] sm:w-[460px] lg:w-[540px]"
            >
              <img
                src={src}
                alt={`${lomba.judul} poster ${idx + 1}`}
                className="h-full w-full object-cover"
              />
            </div>
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
          <div className="flex aspect-[700/394] items-end rounded-xl bg-[#d9d9d9] p-6">
            <span className="font-display text-xl font-semibold text-black/50">
              {lomba.judul}
            </span>
          </div>
          <div className="hidden aspect-[700/394] rounded-xl bg-[#d9d9d9] md:block" />
          <div className="hidden aspect-[700/394] rounded-xl bg-[#d9d9d9] md:block" />
        </div>
      )}

      {/* Content */}
      <div className="mx-auto mt-12 grid max-w-5xl grid-cols-1 gap-12 lg:grid-cols-3">
        <div className="space-y-8 lg:col-span-2">
          <div>
            <p className="text-lg text-[#777777]">Title</p>
            <h1 className="mt-1 font-display text-3xl font-semibold text-black sm:text-4xl">
              {lomba.judul}
            </h1>
            <p className="mt-2 text-sm text-[#4f4f4f]">
              Penyelenggara:{' '}
              <span className="font-medium text-black">
                {lomba.penyelenggara || lomba.pemosting?.nama || '-'}
              </span>
              {lomba.pemosting?.nama &&
                lomba.penyelenggara !== lomba.pemosting.nama && (
                  <span> • Diposting oleh {lomba.pemosting.nama}</span>
                )}
            </p>
          </div>

          <div>
            <p className="text-lg text-[#777777]">Description</p>
            <p className="mt-2 whitespace-pre-line text-lg leading-relaxed text-black sm:text-xl">
              {lomba.deskripsi}
            </p>
          </div>

          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2">
            <div>
              <p className="text-lg text-[#777777]">Category</p>
              <p className="mt-1 text-xl font-medium text-black">
                {lomba.kategori?.nama || '-'}
              </p>
            </div>

            <div>
              <p className="text-lg text-[#777777]">Status</p>
              <span className="mt-1 inline-block rounded-full bg-[#ebebeb] px-4 py-1 text-base font-medium text-black">
                {getStatusLabel(lomba.status)}
              </span>
            </div>

            <div>
              <p className="text-lg text-[#777777]">Open</p>
              <p className="mt-1 text-xl text-black">
                {formatDateDisplay(lomba.tanggal_buka)}
              </p>
            </div>

            <div>
              <p className="text-lg text-[#777777]">Close</p>
              <p className="mt-1 text-xl text-black">
                {formatDateDisplay(lomba.tanggal_tutup)}
              </p>
            </div>

            <div>
              <p className="text-lg text-[#777777]">Quota</p>
              <p className="mt-1 text-xl text-black">
                {lomba.kuota == null
                  ? 'Tanpa batas'
                  : `${lomba.kuota} peserta (sisa ${lomba.sisa_kuota ?? lomba.kuota})`}
              </p>
            </div>
          </div>
        </div>

        {/* Action Sidebar */}
        <aside className="space-y-6">
          {actionMsg && (
            <div className="rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
              {actionMsg}
            </div>
          )}
          {actionError && (
            <div className="rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
              {actionError}
            </div>
          )}

          {isOwner ? (
            <div className="space-y-5 rounded-3xl border border-black/15 bg-white p-6">
              <div>
                <h2 className="font-display text-xl font-semibold text-black">
                  Kelola Lomba
                </h2>
                <p className="mt-1 text-xs text-[#777777]">
                  Kamu adalah penyelenggara lomba ini.
                </p>
              </div>

              <div className="flex flex-col gap-2.5">
                <Link
                  to={`/competitions/${lomba.id}/edit`}
                  className="inline-flex items-center justify-center gap-2 rounded-full bg-[#fab34a] px-5 py-3 text-sm font-semibold text-black transition hover:bg-[#e59d32]"
                >
                  <Edit3 size={16} /> Edit Competition
                </Link>

                <button
                  type="button"
                  disabled={submitting}
                  onClick={handleDelete}
                  className="inline-flex cursor-pointer items-center justify-center gap-2 rounded-full border border-red-300 px-5 py-3 text-sm font-medium text-red-600 transition hover:bg-red-50 disabled:opacity-50"
                >
                  <Trash2 size={16} /> Delete Competition
                </button>
              </div>

              <div className="border-t border-black/10 pt-4">
                <p className="mb-2.5 text-sm font-medium text-black">
                  Kurasi Status
                </p>
                <div className="grid grid-cols-3 gap-2">
                  {['draft', 'terbit', 'ditutup'].map((st) => (
                    <button
                      key={st}
                      type="button"
                      disabled={submitting || lomba.status === st}
                      onClick={() => handleKurasi(st)}
                      className={`cursor-pointer rounded-full px-3 py-2 text-xs font-semibold transition ${
                        lomba.status === st
                          ? 'bg-black text-white'
                          : 'bg-[#ebebeb] text-black hover:bg-[#d9d9d9]'
                      } disabled:cursor-default`}
                    >
                      {getStatusLabel(st)}
                    </button>
                  ))}
                </div>
              </div>

              <div className="border-t border-black/10 pt-4">
                <div className="flex items-center justify-between">
                  <p className="inline-flex items-center gap-1.5 text-sm font-medium text-black">
                    <Users size={16} /> Pendaftar ({registrations.length})
                  </p>
                </div>

                {registrations.length === 0 ? (
                  <p className="mt-3 text-xs text-[#777777]">
                    Belum ada peserta yang mendaftar.
                  </p>
                ) : (
                  <ul className="mt-3 max-h-64 space-y-2.5 overflow-y-auto pr-1">
                    {registrations.map((reg) => (
                      <li
                        key={reg.id}
                        className="rounded-2xl bg-[#ebebeb]/70 px-3.5 py-2.5 text-xs"
                      >
                        <div className="flex items-center justify-between gap-2">
                          <span className="font-semibold text-black">
                            {reg.peserta?.nama || 'Peserta'}
                          </span>
                          <span
                            className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${
                              reg.status === 'terdaftar'
                                ? 'bg-[#fab34a]/30 text-black'
                                : 'bg-black/10 text-[#4f4f4f]'
                            }`}
                          >
                            {reg.status}
                          </span>
                        </div>
                        {reg.peserta?.email && (
                          <p className="mt-0.5 text-[#4f4f4f]">
                            {reg.peserta.email}
                          </p>
                        )}
                        {reg.catatan && (
                          <p className="mt-1 italic text-[#4f4f4f]">
                            &ldquo;{reg.catatan}&rdquo;
                          </p>
                        )}
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          ) : (
            <form
              onSubmit={handleRegister}
              className="space-y-4 rounded-3xl border border-black/15 bg-white p-6"
            >
              <h2 className="font-display text-xl font-semibold text-black">
                Pendaftaran Peserta
              </h2>

              <div>
                <label className="mb-1.5 block text-sm font-medium text-black">
                  Catatan (opsional)
                </label>
                <textarea
                  rows={3}
                  maxLength={500}
                  disabled={!canRegister || submitting}
                  value={catatan}
                  onChange={(e) => setCatatan(e.target.value)}
                  placeholder="Misal: nama tim, link portofolio, atau catatan singkat..."
                  className="w-full rounded-2xl border border-black/30 px-4 py-3 text-sm text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none disabled:bg-[#ebebeb]/60"
                />
              </div>

              <button
                type="submit"
                disabled={!canRegister || submitting}
                className="w-full cursor-pointer rounded-full bg-[#fab34a] py-3.5 text-base font-semibold text-black transition hover:bg-[#e59d32] disabled:cursor-not-allowed disabled:bg-[#d9d9d9] disabled:text-[#4f4f4f]"
              >
                {submitting ? 'Memproses...' : registerLabel}
              </button>

              {isRegistered && (
                <p className="text-center text-xs text-[#4f4f4f]">
                  Cek atau batalkan pendaftaranmu di halaman{' '}
                  <Link to="/history" className="font-semibold underline">
                    History
                  </Link>
                  .
                </p>
              )}
            </form>
          )}
        </aside>
      </div>
    </main>
  );
}
