import { useState } from "react";
import { useAuth } from "../auth.jsx";
import { ErrorState } from "../components/States.jsx";

export default function ChangePassword() {
  const { user, changePassword, logout } = useAuth();
  const [current, setCurrent] = useState("");
  const [next, setNext] = useState("");
  const [again, setAgain] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const mismatch = again && next !== again;

  async function submit(e) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try { await changePassword(current, next); } catch (err) { setError(err); } finally { setBusy(false); }
  }

  return (
    <div className="login-wrap">
      <form className="panel panel-pad login-card" onSubmit={submit}>
        <h1 style={{ fontSize: 20, margin: "0 0 6px" }}>Choose a new password</h1>
        <p className="small muted" style={{ marginBottom: 18 }}>
          Welcome, {user.full_name}. Your account was created with a temporary password; set your own to continue.
        </p>
        <label className="field">Temporary password
          <input type="password" autoComplete="current-password" value={current} onChange={(e) => setCurrent(e.target.value)} required />
        </label>
        <label className="field" style={{ marginTop: 12 }}>New password (at least 10 characters)
          <input type="password" autoComplete="new-password" minLength={10} value={next} onChange={(e) => setNext(e.target.value)} required />
        </label>
        <label className="field" style={{ marginTop: 12 }}>New password again
          <input type="password" autoComplete="new-password" value={again} onChange={(e) => setAgain(e.target.value)} required />
        </label>
        {mismatch && <p className="small" style={{ color: "#b3261e", marginTop: 8 }}>The new passwords don't match.</p>}
        {error && <div style={{ marginTop: 12 }}><ErrorState error={error} /></div>}
        <button className="btn primary" style={{ marginTop: 16, width: "100%" }} disabled={busy || mismatch || next.length < 10}>
          {busy ? "Saving…" : "Save and continue"}
        </button>
        <p className="small muted" style={{ marginTop: 14 }}>
          <button type="button" className="btn-link dark" onClick={logout}>Sign out</button>
        </p>
      </form>
    </div>
  );
}
