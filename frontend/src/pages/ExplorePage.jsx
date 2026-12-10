import { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import AuthPromptBanner from '../components/AuthPromptBanner';
import CompetitionCard from '../components/CompetitionCard';
import { LoadingGrid } from '../components/LoadingGrid';
import { useAuth } from '../context/AuthContext';
import { lopedApi } from '../api/lopedApi';

export default function ExplorePage() {
  const { isAuthenticated, user } = useAuth();
  const [searchParams, setSearchParams] = useSearchParams();

  const searchQuery = searchParams.get('q') || '';
  const selectedCategory = searchParams.get('kategori_id') || '';
  const currentPage = Math.max(1, Number(searchParams.get('page')) || 1);

  const [categories, setCategories] = useState([]);
  const [items, setItems] = useState([]);
  const [meta, setMeta] = useState({ current_page: 1, last_page: 1, total: 0 });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (!isAuthenticated) return;
    let cancelled = false;

    lopedApi
      .getCategories()
      .then((data) => {
        if (!cancelled) setCategories(data);
      })
      .catch(() => {});

    return () => {
      cancelled = true;
    };
  }, [isAuthenticated]);

  useEffect(() => {
    if (!isAuthenticated) {
      setItems([]);
      return;
    }

    let cancelled = false;
    setLoading(true);
    setError(null);

    lopedApi
      .getCompetitions({
        q: searchQuery,
        kategori_id: selectedCategory,
        status: 'terbit',
        page: currentPage,
        per_page: 12,
      })
      .then((res) => {
        if (cancelled) return;
        setItems(res.data || []);
        setMeta(
          res.meta || {
            current_page: currentPage,
            last_page: 1,
            total: (res.data || []).length,
          },
        );
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err.message || 'Gagal memuat daftar lomba.');
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [isAuthenticated, searchQuery, selectedCategory, currentPage]);

  const updateFilter = (next) => {
    const params = new URLSearchParams(searchParams);
    for (const [k, v] of Object.entries(next)) {
      if (v === '' || v == null) {
        params.delete(k);
      } else {
        params.set(k, String(v));
      }
    }
    setSearchParams(params);
  };

  return (
    <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12 lg:pt-14">
      <section className="text-center">
        <h1 className="font-display text-5xl font-semibold tracking-tight text-black sm:text-7xl lg:text-[84px] dark:text-white">
          <span className="text-[#fab34a]">Lo</span>mba{' '}
          <span className="text-[#fab34a]">Ped</span>ia
        </h1>
        <p className="mx-auto mt-3 max-w-md font-display text-xl font-medium leading-snug text-black sm:text-3xl dark:text-white/90">
          Search and WIN your Competition
        </p>
      </section>

      {!isAuthenticated ? (
        <AuthPromptBanner />
      ) : (
        <>
          <section className="mt-10 flex flex-wrap items-center justify-between gap-4">
            <div className="flex flex-wrap items-center gap-2.5">
              <button
                type="button"
                onClick={() => updateFilter({ kategori_id: '', page: '' })}
                className={`cursor-pointer rounded-full px-5 py-2 text-sm font-medium transition ${
                  selectedCategory === ''
                    ? 'bg-[#fab34a] text-black'
                    : 'bg-[#ebebeb] text-black/80 hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white/80 dark:hover:bg-[#333740]'
                }`}
              >
                All Categories
              </button>
              {categories.map((cat) => (
                <button
                  key={cat.id}
                  type="button"
                  onClick={() =>
                    updateFilter({ kategori_id: cat.id, page: '' })
                  }
                  className={`cursor-pointer rounded-full px-5 py-2 text-sm font-medium transition ${
                    String(cat.id) === String(selectedCategory)
                      ? 'bg-[#fab34a] text-black'
                      : 'bg-[#ebebeb] text-black/80 hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white/80 dark:hover:bg-[#333740]'
                  }`}
                >
                  {cat.nama}
                </button>
              ))}
            </div>

            {searchQuery && (
              <div className="flex items-center gap-2 text-sm text-[#4f4f4f] dark:text-[#b0b5bf]">
                <span>
                  Search:{' '}
                  <strong className="text-black dark:text-white">
                    &ldquo;{searchQuery}&rdquo;
                  </strong>
                </span>
                <button
                  type="button"
                  onClick={() => updateFilter({ q: '', page: '' })}
                  className="cursor-pointer rounded-full bg-[#ebebeb] px-3 py-1 text-xs font-medium text-black hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white dark:hover:bg-[#333740]"
                >
                  Reset
                </button>
              </div>
            )}
          </section>

          <section className="mt-8">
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
                  Belum ada lomba yang cocok
                </p>
                <p className="mt-2 text-sm text-[#777777] dark:text-[#9ca3af]">
                  Coba ubah kata kunci pencarian atau pilih kategori lain.
                </p>
              </div>
            ) : (
              <div className="grid grid-cols-1 gap-x-8 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
                {items.map((lomba) => {
                  const isMine = lomba.pemosting?.id === user?.id;
                  return (
                    <CompetitionCard
                      key={lomba.id}
                      lomba={lomba}
                      extraBadge={
                        isMine ? (
                          <span className="rounded-full bg-white/90 px-3 py-1 text-xs font-semibold text-black shadow-sm dark:bg-[#1b1d21]/90 dark:text-white">
                            Milikmu
                          </span>
                        ) : null
                      }
                    />
                  );
                })}
              </div>
            )}

            {meta.last_page > 1 && (
              <div className="mt-12 flex items-center justify-center gap-3">
                <button
                  type="button"
                  disabled={meta.current_page <= 1}
                  onClick={() =>
                    updateFilter({ page: meta.current_page - 1 })
                  }
                  className="cursor-pointer rounded-full border border-black/20 px-5 py-2 text-sm font-medium text-black transition hover:bg-[#ebebeb] disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/20 dark:text-white dark:hover:bg-[#272a30]"
                >
                  Previous
                </button>
                <span className="text-sm text-[#4f4f4f] dark:text-[#b0b5bf]">
                  Page {meta.current_page} of {meta.last_page}
                </span>
                <button
                  type="button"
                  disabled={meta.current_page >= meta.last_page}
                  onClick={() =>
                    updateFilter({ page: meta.current_page + 1 })
                  }
                  className="cursor-pointer rounded-full border border-black/20 px-5 py-2 text-sm font-medium text-black transition hover:bg-[#ebebeb] disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/20 dark:text-white dark:hover:bg-[#272a30]"
                >
                  Next
                </button>
              </div>
            )}
          </section>
        </>
      )}
    </main>
  );
}
