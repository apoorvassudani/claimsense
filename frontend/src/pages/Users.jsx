import { useState } from "react";
import { api, useApi } from "../api.js";
import { ROLE_LABELS, useAuth } from "../auth.jsx";
import { ErrorState, Loading } from "../components/States.jsx";
import { fmtTime } from "../format.js";

export default function Users() {
  const { user: me } = useAuth();
  const users = useApi(() => api.users(), []);
  const emails = useApi(() => api.emailLog(), []);
  const cfg = useApi(() => api.emailSettings(), []);
  const [form, setForm] = useState({ full_name: "", email: "", role: "REVIEWER" });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const [result, setResult] = useState(null);

  async function add(e) {
    e.preventDefault();
    setBusy(true); setError(null); setResult(null);
    try {
      const r = await api.createUser(form);
      setResult(r);
      setForm({ full_name: "", email: "", role: "REVIEWER" });
      users.reload(true); emails.reload(true);
    } catch (err) { setError(err); } finally { setBusy(false); }
  }

  async function reset(u) {
    if (!window.confirm(`Reset the password for ${u.full_name}? They'll get a temporary password.`)) return;
    setError(null); setResult(null);
    try {
      const r = await api.resetPassword(u.user_id);
      setResult({ email: r.email, invitation_sent: r.email_sent, temporary_password: r.temporary_password, reset: true });
      users.reload(true); emails.reload(true);
    } catch (err) { setError(err); }
  }

  async function toggle(u) {
    try { await api.updateUser(u.user_id, { is_active: !u.is_active }); users.reload(true); }
    catch (err) { setError(err); }
  }

  return (
    <>
      <div className="page-head"><div>
        <h1>Users</h1>
        <p className="sub">{cfg.data?.email_enabled
          ? "Add staff by email. They receive an invitation with a temporary password, choose their own on first sign-in, and reviewers and admins confirm each sign-in with an emailed code."
          : "Add staff and choose their role. A temporary password is shown once for you to pass on; they choose their own at first sign-in. Every change is audited."}</p>
      </div></div>

      {cfg.data && (
        <p className="small muted" style={{ marginBottom: 14 }}>
          Email: {cfg.data.email_enabled ? <>sending from <b>{cfg.data.sender}</b></> : <b>not configured</b>} ·
          Two-factor sign-in: <b>{cfg.data.two_factor ? "on" : "off"}</b>
        </p>
      )}

      <section className="section">
        <h2>Add a user</h2>
        <form className="panel panel-pad" onSubmit={add} style={{ display: "grid", gap: 12,
          gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))", alignItems: "end" }}>
          <label className="field">Full name
            <input value={form.full_name} onChange={(e) => setForm({ ...form, full_name: e.target.value })} required minLength={2} />
          </label>
          <label className="field">Email
            <input type="email" value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} required />
          </label>
          <label className="field">Role
            <select value={form.role} onChange={(e) => setForm({ ...form, role: e.target.value })}>
              <option value="INTAKE">Intake</option><option value="REVIEWER">Claims reviewer</option>
              <option value="ADMIN">Admin</option>
            </select>
          </label>
          <button className="btn primary" disabled={busy}>
            {busy ? "Adding…" : cfg.data?.email_enabled ? "Add and send invitation" : "Add user"}
          </button>
        </form>
        {error && <div style={{ marginTop: 10 }}><ErrorState error={error} /></div>}
        {result && (
          <div className="panel panel-pad" style={{ marginTop: 10 }}>
            {result.invitation_sent
              ? <>{result.reset ? "New temporary password" : "Invitation"} emailed to <b>{result.email}</b>.</>
              : <>Share this temporary password with <b>{result.email}</b> (shown once; they'll choose their own at
                  first sign-in): <code>{result.temporary_password}</code></>}
          </div>
        )}
      </section>

      <section className="section">
        <h2>Staff</h2>
        {users.loading ? <Loading /> : users.error ? <ErrorState error={users.error} /> : (
          <div className="table-wrap"><table>
            <thead><tr><th>Name</th><th>Email (sign-in)</th><th>Role</th><th>Status</th><th /></tr></thead>
            <tbody>
              {users.data.map((u) => (
                <tr key={u.user_id}>
                  <td>{u.full_name}</td><td>{u.email || "—"}</td><td>{ROLE_LABELS[u.role]}</td>
                  <td>{!u.is_active ? "Deactivated" : u.must_change_password ? "Invited" : "Active"}</td>
                  <td>{u.username !== me.username && (
                    <div className="btn-row" style={{ gap: 6 }}>
                      <button className="btn" onClick={() => reset(u)}>Reset password</button>
                      <button className="btn" onClick={() => toggle(u)}>{u.is_active ? "Deactivate" : "Reactivate"}</button>
                    </div>
                  )}</td>
                </tr>
              ))}
            </tbody>
          </table></div>
        )}
      </section>

      {cfg.data?.email_enabled && <section className="section">
        <h2>Recent emails</h2>
        {emails.loading ? <Loading /> : emails.error ? <ErrorState error={emails.error} /> : !emails.data.length
          ? <p className="small muted">No emails yet.</p> : (
          <div className="table-wrap"><table>
            <thead><tr><th>When</th><th>Type</th><th>To</th><th>Subject</th><th>Result</th></tr></thead>
            <tbody>
              {emails.data.map((e, i) => (
                <tr key={i}>
                  <td>{fmtTime(e.created_at)}</td><td>{e.kind.replace("_", " ").toLowerCase()}</td><td>{e.recipient}</td>
                  <td>{e.subject}</td><td>{e.status === "SENT" ? "Sent" : `Failed (${e.error_type})`}</td>
                </tr>
              ))}
            </tbody>
          </table></div>
        )}
      </section>}
    </>
  );
}
