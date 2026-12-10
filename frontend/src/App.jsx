import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import Navbar from './components/Navbar';
import { AuthProvider } from './context/AuthContext';
import { ThemeProvider } from './context/ThemeContext';
import AuthPage from './pages/AuthPage';
import CompetitionDetailPage from './pages/CompetitionDetailPage';
import CompetitionFormPage from './pages/CompetitionFormPage';
import ExplorePage from './pages/ExplorePage';
import HistoryPage from './pages/HistoryPage';
import MyCompetitionsPage from './pages/MyCompetitionsPage';

export default function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <BrowserRouter>
          <div className="min-h-screen bg-white text-black transition-colors dark:bg-[#111214] dark:text-[#f3f4f6]">
            <Navbar />
            <Routes>
              <Route path="/" element={<ExplorePage />} />
              <Route path="/login" element={<AuthPage mode="login" />} />
              <Route path="/register" element={<AuthPage mode="register" />} />
              <Route path="/my-competitions" element={<MyCompetitionsPage />} />
              <Route
                path="/competitions/new"
                element={<CompetitionFormPage />}
              />
              <Route
                path="/competitions/:id"
                element={<CompetitionDetailPage />}
              />
              <Route
                path="/competitions/:id/edit"
                element={<CompetitionFormPage />}
              />
              <Route path="/history" element={<HistoryPage />} />
              <Route path="*" element={<Navigate to="/" replace />} />
            </Routes>
          </div>
        </BrowserRouter>
      </AuthProvider>
    </ThemeProvider>
  );
}
