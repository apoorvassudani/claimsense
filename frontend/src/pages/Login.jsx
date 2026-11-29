import { useState } from "react";
import { useAuth } from "../auth.jsx";
import { ErrorState } from "../components/States.jsx";

const Brand = () => (
  <div className="login-brand">
    <svg width="30" height="30" viewBox="0 0 32 32" aria-hidden="true">
      <rect width="32" height="32" rx="7" fill="#2457A6" />
      <path d="M9 17l5 5 9-12" stroke="#fff" strokeWidth="3.5" fill="none" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
    <h1>ClaimSense</h1>
  </div>
);

export default function Login() {
  const { login, verifyCode } = useAuth();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [challenge, setChallenge] = useState(null);
  const [code, setCode] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  async function run(fn) {
    setBusy(true);
    setError(null);
    try { await fn(); } catch (err) { setError(err); } finally { setBusy(false); }
  }

  const submitPassword = (e) => {
    e.preventDefault();
    run(async () => {
      const r = await login(email, password);
      if (r.challenge) { setChallenge(r.challenge); setCode(""); }
    });
  };
  const submitCode = (e) => { e.preventDefault(); run(() => verifyCode(challenge.challenge_id, code)); };
  const resend = () => run(async () => {
    const r = await login(email, password);
    if (r.challenge) { setChallenge(r.challenge); setCode(""); }
  });

  if (challenge) {
    return (
      <div className="login-wrap">
        <form className="panel panel-pad login-card" onSubmit={submitCode}>
          <Brand />
          <p className="small muted" style={{ marginBottom: 18 }}>
            We emailed a 6-digit sign-in code to <b>{challenge.sent_to}</b>. It expires in 10 minutes.
          </p>
          <label className="field">
            Sign-in code
            <input autoFocus inputMode="numeric" autoComplete="one-time-code" maxLength={6} pattern="\d{6}" value={code}
                   onChange={(e) => setCode(e.target.value.replace(/\D/g, ""))} required />
          </label>
          {error && <div style={{ marginTop: 12 }}><ErrorState error={error} /></div>}
          <button className="btn primary" style={{ marginTop: 16, width: "100%" }} disabled={busy || code.length !== 6}>
            {busy ? "Checking…" : "Verify and sign in"}
          </button>
          <p className="small muted" style={{ marginTop: 14 }}>
            No email? Check spam, or <button type="button" className="btn-link dark" onClick={resend} disabled={busy}>send
            a new code</button> · <button type="button" className="btn-link dark" onClick={() => setChallenge(null)}>use a
            different account</button>
          </p>
        </form>
      </div>
    );
  }

  return (
    <div className="login-wrap">
      <form className="panel panel-pad login-card" onSubmit={submitPassword}>
        <Brand />
        <p className="small muted" style={{ marginBottom: 18 }}>Sign in with your staff email.</p>
        <label className="field">
          Email
          <input autoFocus type="text" autoComplete="username" value={email} onChange={(e) => setEmail(e.target.value)}
                 placeholder="name@company.com" required />
        </label>
        <label className="field" style={{ marginTop: 12 }}>
          Password
          <input type="password" autoComplete="current-password" value={password}
                 onChange={(e) => setPassword(e.target.value)} required />
        </label>
        {error && <div style={{ marginTop: 12 }}><ErrorState error={error} /></div>}
        <button className="btn primary" style={{ marginTop: 16, width: "100%" }} disabled={busy}>
          {busy ? "Signing in…" : "Sign in"}
        </button>
        <p className="small muted" style={{ marginTop: 16 }}>
          Reviewers and admins get a sign-in code by email. Educational project on synthetic data.
        </p>
      </form>
    </div>
  );
}
