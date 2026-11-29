import { Suspense, lazy, useEffect } from "react";
import { NavLink, Route, Routes } from "react-router-dom";
import { ClaimsIndexProvider } from "./claimsIndex.jsx";
import { api, useApi } from "./api.js";
import ClaimsQueue from "./pages/ClaimsQueue.jsx";
import ClaimDetail from "./pages/ClaimDetail.jsx";
import NewClaim from "./pages/NewClaim.jsx";
import TraceView from "./pages/TraceView.jsx";
import { Empty, Loading } from "./components/States.jsx";
import { AuthProvider, ROLE_LABELS, useAuth } from "./auth.jsx";
import Login from "./pages/Login.jsx";
import ChangePassword from "./pages/ChangePassword.jsx";

const GraphExplorer = lazy(() => import("./pages/GraphExplorer.jsx"));
const Monitoring = lazy(() => import("./pages/Monitoring.jsx"));
const Users = lazy(() => import("./pages/Users.jsx"));
const Settings = lazy(() => import("./pages/Settings.jsx"));
const Rules = lazy(() => import("./pages/Rules.jsx"));

const icons = {
  queue: <path d="M4 6h16M4 12h16M4 18h10" />,
  add: <path d="M12 5v14M5 12h14" />,
  graph: (
    <>
      <circle cx="6" cy="7" r="2.5" /><circle cx="18" cy="6" r="2.5" /><circle cx="12" cy="17" r="2.5" />
      <path d="M8.2 8.3l2.6 6.4M15.9 7.6l-2.8 7.2M8.5 6.8l7-.6" />
    </>
  ),
  pulse: <path d="M3 12h4l2.5-6 4 12 2.5-6H21" />,
  gear: (
    <>
      <circle cx="12" cy="12" r="3" />
      <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z" />
    </>
  ),
  sliders: (
    <>
      <path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12M20 18h0" />
      <circle cx="16" cy="6" r="2" /><circle cx="10" cy="12" r="2" /><circle cx="18" cy="18" r="2" />
    </>
  ),
  users: (
    <>
      <circle cx="9" cy="8" r="3.2" /><path d="M3.5 19c.8-3.2 3-5 5.5-5s4.7 1.8 5.5 5" />
      <circle cx="17" cy="9" r="2.4" /><path d="M16 14.2c2.2.2 3.9 1.8 4.5 4.3" />
    </>
  ),
};
const Icon = ({ name }) => (
  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8"
       strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{icons[name]}</svg>
);

export default function App() {
  return (
    <AuthProvider>
      <Gate />
    </AuthProvider>
  );
}

function Gate() {
  const { user, checking } = useAuth();
  if (checking) return <Loading label="Checking your sign-in…" />;
  if (!user) return <Login />;
  if (user.must_change_password) return <ChangePassword />;
  return <Shell />;
}

// A reminder on every page while a failure simulation is on, so it can't be forgotten after a demo.
function SimulationBanner() {
  const { can } = useAuth();
  const health = useApi(() => api.health(), [], { refreshMs: 20000 });
  useEffect(() => {
    const again = () => health.reload(true);
    window.addEventListener("claimsense:simulation-changed", again);
    return () => window.removeEventListener("claimsense:simulation-changed", again);
  }, [health]);
  const mode = health.data?.simulation;
  if (!mode) return null;
  return (
    <div className="notice warn" role="status" style={{ marginBottom: 16 }}>
      <strong>Failure simulation is on ({mode}).</strong> AI calls fail on purpose.{" "}
      {can("admin") && <NavLink to="/settings">Turn it off in Settings</NavLink>}
    </div>
  );
}

const NotAllowed = ({ who = "claims reviewers and admins" }) => (
  <Empty title="Not available for your role">This page is for {who}.</Empty>
);

function Shell() {
  const { user, logout, can } = useAuth();
  return (
    <ClaimsIndexProvider>
      <div className="shell">
        <aside className="sidebar">
          <div className="brand">
            <svg width="26" height="26" viewBox="0 0 32 32" aria-hidden="true">
              <rect width="32" height="32" rx="7" fill="#2457A6" />
              <path d="M9 17l5 5 9-12" stroke="#fff" strokeWidth="3.5" fill="none" strokeLinecap="round" strokeLinejoin="round" />
            </svg>
            ClaimSense
          </div>
          <nav className="nav" aria-label="Main">
            <NavLink to="/" end><Icon name="queue" />Claims queue</NavLink>
            <NavLink to="/claims/new"><Icon name="add" />New claim</NavLink>
            {can("graph") && <NavLink to="/graph"><Icon name="graph" />Fraud graph</NavLink>}
            {can("monitor") && <NavLink to="/monitoring"><Icon name="pulse" />Monitoring</NavLink>}
            {can("admin") && <NavLink to="/rules"><Icon name="sliders" />Rules</NavLink>}
            {can("admin") && <NavLink to="/users"><Icon name="users" />Users</NavLink>}
            {can("admin") && <NavLink to="/settings"><Icon name="gear" />Settings</NavLink>}
          </nav>
          <div className="user-box">
            <div className="user-name">{user.full_name}</div>
            <div className="user-role">{ROLE_LABELS[user.role]}</div>
            <div className="user-role" title={user.email || user.username}>{user.email || user.username}</div>
            <button className="btn-link" onClick={logout}>Sign out</button>
          </div>
          <p className="sidebar-note">
            Educational project on synthetic data. ClaimSense flags claims for review. People make the decisions.
          </p>
        </aside>
        <main className="main">
          <SimulationBanner />
          <Suspense fallback={<Loading />}>
          <Routes>
            <Route path="/" element={<ClaimsQueue />} />
            <Route path="/claims/new" element={<NewClaim />} />
            <Route path="/claims/:id" element={<ClaimDetail />} />
            <Route path="/graph" element={can("graph") ? <GraphExplorer /> : <NotAllowed />} />
            <Route path="/graph/:id" element={can("graph") ? <GraphExplorer /> : <NotAllowed />} />
            <Route path="/monitoring" element={can("monitor") ? <Monitoring /> : <NotAllowed />} />
            <Route path="/users" element={can("admin") ? <Users /> : <NotAllowed who="admins" />} />
            <Route path="/rules" element={can("admin") ? <Rules /> : <NotAllowed who="admins" />} />
            <Route path="/settings" element={can("admin") ? <Settings /> : <NotAllowed who="admins" />} />
            <Route path="/runs/:runId" element={can("monitor") ? <TraceView /> : <NotAllowed />} />
            <Route path="/traces/:traceId" element={can("monitor") ? <TraceView /> : <NotAllowed />} />
            <Route path="*" element={<Empty title="This page doesn't exist">Use the menu to go back to the claims queue.</Empty>} />
          </Routes>
          </Suspense>
        </main>
      </div>
    </ClaimsIndexProvider>
  );
}
