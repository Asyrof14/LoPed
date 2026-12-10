import { useCallback, useEffect, useState } from 'react';
import { Award, ExternalLink } from 'lucide-react';
import AuthPromptBanner from '../components/AuthPromptBanner';
import CompetitionCard from '../components/CompetitionCard';
import { LoadingGrid } from '../components/LoadingGrid';
import { useAuth } from '../context/AuthContext';
import { lopedApi } from '../api/lopedApi';
import { formatDateDisplay, parseApiDate } from '../utils/formatters';

export default function HistoryPage() {
  const { isAuthenticated } = useAuth();
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);
  const [cancellingId, setCancellingId] = useState(null);
  const [feedback, setFeedback] = useState(null);

  const loadHistory = useCallback(async () => {
    if (!isAuthenticated) return;
    setLoading(true);
    setError(null);
    try {
      const data = await lopedApi.getRegistrations();
      setItems(data);
    } catch (err) {
      setError(err.message || 'Gagal memuat riwayat pendaftaran.');
    } finally {
      setLoading(false);
    }
  }, [isAuthenticated]);

  useEffect(() => {
    loadHistory();
  }, [loadHistory]);

  const canCancel = (reg) => {
    if (reg.status !== 'terdaftar' || reg.lomba?.status !== 'terbit') {
      return false;
    }
    const closeAt = parseApiDate(reg.lomba?.tanggal_tutup);
    if (!closeAt) return true;
    return new Date() <= closeAt;
  };

  const handleCancel = async (reg) => {
    const title = reg.lomba?.judul || 'lomba ini';
    if (!window.confirm(`Batalkan pendaftaran pada "${title}"?`)) {
      return;
    }

    setCancellingId(reg.id);
    setFeedback(null);
    setError(null);
    try {
      await lopedApi.cancelRegistration(reg.id);
      setFeedback(`Pendaftaran "${title}" berhasil dibatalkan.`);
      await loadHistory();
    } catch (err) {
      setError(err.message || 'Gagal membatalkan pendaftaran.');
    } finally {
      setCancellingId(null);
    }
  };

  return (
    <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12 lg:pt-14">
      <section>
        <h1 className="font-display text-4xl font-medium tracking-tight text-black sm:text-5xl lg:text-[56px] dark:text-white">
          History
        </h1>
        <p className="mt-2 text-lg text-black/80 sm:text-2xl dark:text-white/75">
          This is your History page
        </p>
      </section>

      {!isAuthenticated ? (
        <AuthPromptBanner
          title="Masuk untuk melihat riwayat pendaftaran"
          description="Sign In untuk melihat lomba yang sudah kamu daftari beserta status pendaftarannya."
        />
      ) : (
        <section className="mt-10">
          {feedback && (
            <div className="mb-6 rounded-2xl border border-emerald-200 bg-emerald-50 px-5 py-4 text-sm text-emerald-800 dark:border-emerald-500/30 dark:bg-emerald-500/10 dark:text-emerald-300">
              {feedback}
            </div>
          )}
          {error && (
            <div className="mb-6 rounded-2xl border border-red-200 bg-red-50 px-5 py-4 text-sm text-red-700 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-300">
              {error}
            </div>
          )}

          {loading ? (
            <LoadingGrid count={6} />
          ) : items.length === 0 ? (
            <div className="rounded-3xl border border-black/10 bg-[#ebebeb]/40 px-6 py-16 text-center dark:border-white/10 dark:bg-[#1b1d21]">
              <p className="font-display text-xl font-medium text-black dark:text-white">
                Belum ada riwayat pendaftaran
              </p>
              <p className="mt-2 text-sm text-[#777777] dark:text-[#9ca3af]">
                Lomba yang kamu daftari di halaman Explore akan muncul di sini.
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-1 gap-x-8 gap-y-12 sm:grid-cols-2 lg:grid-cols-3">
              {items.map((reg) => {
                const active = reg.status === 'terdaftar';
                const cancellable = canCancel(reg);

                return (
                  <div key={reg.id} className="flex flex-col">
                    {reg.lomba && (
                      <CompetitionCard
                        lomba={reg.lomba}
                        extraBadge={
                          <span
                            className={`rounded-full px-3 py-1 text-xs font-semibold shadow-sm ${
                              active
                                ? 'bg-[#fab34a] text-black'
                                : 'bg-black/80 text-white'
                            }`}
                          >
                            {active ? 'Terdaftar' : 'Dibatalkan'}
                          </span>
                        }
                      />
                    )}

                    <div className="mt-3 flex flex-wrap items-center justify-between gap-3 border-t border-black/10 pt-3 text-xs text-[#4f4f4f] dark:border-white/10 dark:text-[#b0b5bf]">
                      <div className="min-w-0">
                        <p>Daftar: {formatDateDisplay(reg.tanggal_daftar)}</p>
                        {reg.catatan && (
                          <p className="mt-0.5 line-clamp-1 italic">
                            Catatan: {reg.catatan}
                          </p>
                        )}
                      </div>

                      <div className="flex shrink-0 items-center gap-2">
                        {reg.sertifikat && (
                          <a
                            href={reg.sertifikat}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="inline-flex items-center gap-1.5 rounded-full bg-[#fab34a] px-3.5 py-1.5 text-xs font-semibold text-black transition hover:bg-[#e59d32]"
                          >
                            <Award size={13} />
                            <span>Sertifikat</span>
                            <ExternalLink size={11} />
                          </a>
                        )}

                        {cancellable && (
                          <button
                            type="button"
                            disabled={cancellingId === reg.id}
                            onClick={() => handleCancel(reg)}
                            className="cursor-pointer rounded-full border border-red-300 px-3.5 py-1.5 text-xs font-medium text-red-600 transition hover:bg-red-50 disabled:opacity-50 dark:border-red-500/40 dark:text-red-400 dark:hover:bg-red-500/10"
                          >
                            {cancellingId === reg.id
                              ? 'Membatalkan...'
                              : 'Batalkan'}
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </section>
      )}
    </main>
  );
}
