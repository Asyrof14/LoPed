import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import AuthPromptBanner from '../components/AuthPromptBanner';
import CompetitionCard from '../components/CompetitionCard';
import { LoadingGrid } from '../components/LoadingGrid';
import { useAuth } from '../context/AuthContext';
import { lopedApi } from '../api/lopedApi';

const STATUS_TABS = [
  { key: 'all', label: 'All' },
  { key: 'terbit', label: 'Terbit' },
  { key: 'draft', label: 'Draft' },
  { key: 'ditutup', label: 'Ditutup' },
];

export default function MyCompetitionsPage() {
  const { isAuthenticated, user } = useAuth();
  const [items, setItems] = useState([]);
  const [statusFilter, setStatusFilter] = useState('all');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (!isAuthenticated) return;

    let cancelled = false;
    setLoading(true);
    setError(null);

    lopedApi
      .getCompetitions({ per_page: 50 })
      .then((res) => {
        if (cancelled) return;
        const mine = (res.data || []).filter(
          (item) => item.pemosting?.id === user?.id,
        );
        setItems(mine);
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err.message || 'Gagal memuat lomba milikmu.');
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [isAuthenticated, user?.id]);

  const filteredItems = useMemo(() => {
    if (statusFilter === 'all') return items;
    return items.filter((item) => item.status === statusFilter);
  }, [items, statusFilter]);

  return (
    <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12 lg:pt-14">
      <section>
        <h1 className="font-display text-4xl font-medium tracking-tight text-black sm:text-5xl lg:text-[56px] dark:text-white">
          My Own Competition
        </h1>
        <p className="mt-2 text-lg text-black/80 sm:text-2xl dark:text-white/75">
          This is your own competition page
        </p>

        {isAuthenticated && (
          <div className="mt-7 flex flex-wrap items-center justify-between gap-4">
            <Link
              to="/competitions/new"
              className="inline-flex items-center justify-center rounded-full bg-[#fab34a] px-8 py-4 text-base font-medium text-black transition hover:bg-[#e59d32] sm:text-lg"
            >
              + Create New Competition
            </Link>

            <div className="flex flex-wrap items-center gap-2">
              {STATUS_TABS.map((tab) => (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setStatusFilter(tab.key)}
                  className={`cursor-pointer rounded-full px-5 py-2 text-sm font-medium transition ${
                    statusFilter === tab.key
                      ? 'bg-black text-white dark:bg-[#fab34a] dark:text-black'
                      : 'bg-[#ebebeb] text-black/80 hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white/80 dark:hover:bg-[#333740]'
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </div>
          </div>
        )}
      </section>

      {!isAuthenticated ? (
        <AuthPromptBanner
          title="Masuk untuk mengelola lombamu"
          description="Sign In terlebih dahulu untuk membuat, mengedit, dan mengkurasi lomba milikmu."
        />
      ) : (
        <section className="mt-10">
          {error && (
            <div className="mb-6 rounded-2xl border border-red-200 bg-red-50 px-5 py-4 text-sm text-red-700 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-300">
              {error}
            </div>
          )}

          {loading ? (
            <LoadingGrid count={6} />
          ) : filteredItems.length === 0 ? (
            <div className="rounded-3xl border border-black/10 bg-[#ebebeb]/40 px-6 py-16 text-center dark:border-white/10 dark:bg-[#1b1d21]">
              <p className="font-display text-xl font-medium text-black dark:text-white">
                {items.length === 0
                  ? 'Kamu belum membuat lomba'
                  : 'Tidak ada lomba pada status ini'}
              </p>
              <p className="mt-2 text-sm text-[#777777] dark:text-[#9ca3af]">
                Tekan tombol &ldquo;+ Create New Competition&rdquo; untuk mulai
                memposting lomba baru.
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-1 gap-x-8 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
              {filteredItems.map((lomba) => (
                <CompetitionCard key={lomba.id} lomba={lomba} showStatus />
              ))}
            </div>
          )}
        </section>
      )}
    </main>
  );
}
