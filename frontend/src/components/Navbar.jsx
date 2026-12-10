import { useEffect, useState } from 'react';
import { Link, NavLink, useLocation, useNavigate } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import searchIcon from '../assets/icons/search.svg';
import { useAuth } from '../context/AuthContext';

export default function Navbar() {
  const { user, isAuthenticated, logout } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [mobileOpen, setMobileOpen] = useState(false);

  const searchParams = new URLSearchParams(location.search);
  const urlQuery = searchParams.get('q') || '';
  const [query, setQuery] = useState(urlQuery);

  useEffect(() => {
    setQuery(urlQuery);
  }, [urlQuery]);

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    const trimmed = query.trim();
    setMobileOpen(false);
    navigate(trimmed ? `/?q=${encodeURIComponent(trimmed)}` : '/');
  };

  const handleLogout = async () => {
    await logout();
    setMobileOpen(false);
    navigate('/login');
  };

  const navLinkClass = ({ isActive }) =>
    `text-base lg:text-lg transition-colors whitespace-nowrap ${
      isActive
        ? 'font-semibold text-black underline decoration-[#fab34a] decoration-2 underline-offset-8'
        : 'font-normal text-black/80 hover:text-black'
    }`;

  return (
    <header className="sticky top-0 z-40 border-b border-black/5 bg-white/95 backdrop-blur">
      <div className="mx-auto flex max-w-[1440px] items-center justify-between gap-4 px-5 py-4 sm:px-8 lg:px-12">
        <div className="flex items-center gap-6 xl:gap-10">
          <Link
            to="/"
            className="font-display text-2xl font-black tracking-tight text-black sm:text-[32px]"
          >
            LOPED
          </Link>

          <nav className="hidden items-center gap-6 lg:flex xl:gap-8">
            <NavLink to="/" end className={navLinkClass}>
              Explore
            </NavLink>
            <NavLink to="/my-competitions" className={navLinkClass}>
              My Competition
            </NavLink>
            <NavLink to="/history" className={navLinkClass}>
              History
            </NavLink>
          </nav>
        </div>

        <div className="hidden flex-1 items-center justify-end gap-4 lg:flex xl:gap-5">
          <form
            onSubmit={handleSearchSubmit}
            className="flex h-12 w-full max-w-[340px] items-center gap-3 rounded-full bg-[#ebebeb] px-5 transition focus-within:ring-2 focus-within:ring-[#fab34a]"
          >
            <img
              src={searchIcon}
              alt=""
              width={20}
              height={20}
              className="shrink-0 opacity-80"
            />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Competition..."
              aria-label="Search Competition"
              className="w-full bg-transparent text-sm font-light text-black placeholder:text-[#4f4f4f] focus:outline-none lg:text-base"
            />
          </form>

          {isAuthenticated ? (
            <div className="flex items-center gap-3">
              <div className="flex items-center gap-2.5 rounded-full bg-[#ebebeb] py-1.5 pl-2 pr-4">
                <span className="flex h-8 w-8 items-center justify-center rounded-full bg-[#fab34a] text-sm font-semibold text-black">
                  {user?.nama?.charAt(0)?.toUpperCase() || 'U'}
                </span>
                <span className="max-w-[140px] truncate text-sm font-medium text-black">
                  {user?.nama}
                </span>
              </div>
              <button
                type="button"
                onClick={handleLogout}
                className="cursor-pointer rounded-full bg-[#d9d9d9] px-5 py-2.5 text-sm font-medium text-black transition hover:bg-[#c8c8c8] whitespace-nowrap"
              >
                Sign Out
              </button>
            </div>
          ) : (
            <div className="flex items-center gap-4">
              <Link
                to="/login"
                className="text-base font-normal text-black transition hover:text-black/70 whitespace-nowrap"
              >
                Sign In
              </Link>
              <Link
                to="/register"
                className="rounded-full bg-[#d9d9d9] px-6 py-2.5 text-base font-normal text-black transition hover:bg-[#c8c8c8] whitespace-nowrap"
              >
                Sign Up
              </Link>
            </div>
          )}
        </div>

        <button
          type="button"
          onClick={() => setMobileOpen((prev) => !prev)}
          aria-label="Toggle Menu"
          className="flex h-10 w-10 items-center justify-center rounded-full bg-[#ebebeb] text-black lg:hidden"
        >
          {mobileOpen ? <X size={20} /> : <Menu size={20} />}
        </button>
      </div>

      {mobileOpen && (
        <div className="border-t border-black/10 bg-white px-5 pb-5 pt-4 lg:hidden">
          <form
            onSubmit={handleSearchSubmit}
            className="mb-4 flex h-11 items-center gap-3 rounded-full bg-[#ebebeb] px-4"
          >
            <img src={searchIcon} alt="" width={18} height={18} />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Competition..."
              className="w-full bg-transparent text-sm text-black placeholder:text-[#4f4f4f] focus:outline-none"
            />
          </form>

          <nav className="flex flex-col gap-3">
            <NavLink
              to="/"
              end
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              Explore
            </NavLink>
            <NavLink
              to="/my-competitions"
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              My Competition
            </NavLink>
            <NavLink
              to="/history"
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              History
            </NavLink>
          </nav>

          <div className="mt-4 border-t border-black/10 pt-4">
            {isAuthenticated ? (
              <div className="flex items-center justify-between gap-3">
                <span className="truncate text-sm font-medium">
                  {user?.nama}
                </span>
                <button
                  type="button"
                  onClick={handleLogout}
                  className="rounded-full bg-[#d9d9d9] px-5 py-2 text-sm font-medium text-black"
                >
                  Sign Out
                </button>
              </div>
            ) : (
              <div className="flex items-center gap-3">
                <Link
                  to="/login"
                  onClick={() => setMobileOpen(false)}
                  className="flex-1 rounded-full border border-black py-2 text-center text-sm font-medium"
                >
                  Sign In
                </Link>
                <Link
                  to="/register"
                  onClick={() => setMobileOpen(false)}
                  className="flex-1 rounded-full bg-[#d9d9d9] py-2 text-center text-sm font-medium"
                >
                  Sign Up
                </Link>
              </div>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
