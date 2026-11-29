import { useEffect, useMemo, useState } from "react";
import { api, useApi } from "../api.js";
import { ErrorState, Loading } from "../components/States.jsx";
import { DOC_TYPES, fmtTime } from "../format.js";

const GROUPS = ["Policy checks", "Document consistency", "Across claims", "Admin checks"];
const SEVERITIES = ["HIGH", "MEDIUM", "LOW"];
const clone = (x) => JSON.parse(JSON.stringify(x));
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

export default function Rules() {
  const data = useApi(() => api.rules(), []);
  const [form, setForm] = useState(null);
  const [note, setNote] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const [saved, setSaved] = useState(null);
  const [rv, setRv] = useState(null);

  useEffect(() => { if (data.data) setForm(clone(data.data.settings)); }, [data.data]);

  // poll the background re-verification until it finishes
  useEffect(() => {
    if (!rv?.running) return undefined;
    const t = setInterval(async () => {
      try { const s = await api.reverifyStatus(); setRv(s); if (!s.running) clearInterval(t); } catch { clearInterval(t); }
    }, 1500);
    return () => clearInterval(t);
  }, [rv?.running]);

  const changed = useMemo(() => form && data.data && !same(form, data.data.settings), [form, data.data]);
  if (data.error) return <ErrorState error={data.error} onRetry={data.reload} />;
  if (!data.data || !form) return <Loading label="Loading rules…" />;
  const d = data.data;
  const active = d.history.find((h) => h.is_active);
  const orig = d.settings;

  const setRule = (code, key, value) => setForm((f) => { const n = clone(f); n.rules[code][key] = value; return n; });
  const setParam = (key, value) => setForm((f) => { const n = clone(f); n.params[key] = value === "" ? "" : Number(value); return n; });
  const setTop = (key, value) => setForm((f) => ({ ...clone(f), [key]: value === "" ? "" : Number(value) }));
  const setWeight = (sev, value) => setForm((f) => { const n = clone(f); n.weights[sev] = value === "" ? "" : Number(value); return n; });
  const toggleDoc = (ct, dt) => setForm((f) => {
    const n = clone(f);
    const cur = new Set(n.required_docs[ct]);
    cur.has(dt) ? cur.delete(dt) : cur.add(dt);
    n.required_docs[ct] = [...cur].sort();
    return n;
  });

  async function run(fn) {
    setBusy(true); setError(null);
    try { await fn(); } catch (err) { setError(err); } finally { setBusy(false); }
  }
  const save = () => run(async () => {
    const r = await api.saveRules(form, note);
    setSaved({ version: r.version, changes: r.changes }); setNote("");
    await data.reload(true);
  });
  const activate = (v) => run(async () => {
    await api.activateRules(v); setSaved({ version: v, changes: [v === 1 ? "Restored the default rules" : `Re-activated v${v}`] });
    await data.reload(true);
  });
  const reverify = () => run(async () => setRv(await api.reverify()));

  const mark = (a, b) => (same(a, b) ? "" : " changed");

  return (
    <>
      <div className="page-head"><div>
        <h1>Rules</h1>
        <p className="sub">When a policy changes, tune the checks here, with no code change. Saving creates a new
          version; every claim records the version that scored it, so past decisions stay explainable.</p>
      </div></div>

      <div className="panel panel-pad active-rules">
        <div>
          <strong>Active: rule set v{d.active_version}</strong>
          <span className="small muted"> · {active?.note} · by {active?.created_by} · {fmtTime(active?.created_at)}</span>
        </div>
        {d.active_version !== 1 && (
          <button className="btn" disabled={busy} onClick={() => activate(1)}>Restore defaults (v1)</button>
        )}
      </div>
      {saved && (
        <div className="notice ok" role="status" style={{ marginTop: 12 }}>
          <strong>Rule set v{saved.version} is now active.</strong> {saved.changes.join(" · ")}. It applies to the next
          verification; use "Re-verify open claims" below to apply it now.
        </div>
      )}
      {error && <div style={{ marginTop: 12 }}><ErrorState error={error} /></div>}

      {GROUPS.map((g) => (
        <section className="section" key={g}>
          <h2>{g}</h2>
          <div className="table-wrap"><table className="rules-table checks">
            <thead><tr><th>Check</th><th>On</th><th>Severity</th><th>Settings</th></tr></thead>
            <tbody>
              {d.catalog.filter((c) => c.group === g).map((c) => (
                <tr key={c.code} className={form.rules[c.code].enabled ? "" : "off"}>
                  <td><strong>{c.name}</strong><span className="small muted" style={{ display: "block" }}>{c.description}</span></td>
                  <td className={mark(form.rules[c.code].enabled, orig.rules[c.code].enabled)}>
                    <input type="checkbox" aria-label={`${c.name} on`} checked={form.rules[c.code].enabled}
                           onChange={(e) => setRule(c.code, "enabled", e.target.checked)} />
                  </td>
                  <td className={mark(form.rules[c.code].severity, orig.rules[c.code].severity)}>
                    <select aria-label={`${c.name} severity`} value={form.rules[c.code].severity}
                            onChange={(e) => setRule(c.code, "severity", e.target.value)}>
                      {SEVERITIES.map((s) => <option key={s} value={s}>{s[0] + s.slice(1).toLowerCase()}</option>)}
                    </select>
                  </td>
                  <td>
                    {c.params.length === 0 && <span className="small muted">—</span>}
                    {c.params.map((p) => (
                      <label key={p} className={`param${mark(form.params[p], orig.params[p])}`}>
                        <span className="small">{d.params[p].label}</span>
                        <input type="number" min={d.params[p].min} max={d.params[p].max} value={form.params[p]}
                               onChange={(e) => setParam(p, e.target.value)} />
                      </label>
                    ))}
                  </td>
                </tr>
              ))}
            </tbody>
          </table></div>
        </section>
      ))}

      <section className="section">
        <h2>Required documents</h2>
        <div className="table-wrap"><table className="rules-table">
          <thead><tr><th>Claim type</th>{d.doc_types.map((t) => <th key={t}>{DOC_TYPES[t]}</th>)}</tr></thead>
          <tbody>
            {d.claim_types.map((ct) => (
              <tr key={ct}>
                <td><strong>{ct[0] + ct.slice(1).toLowerCase()}</strong></td>
                {d.doc_types.map((t) => {
                  const on = form.required_docs[ct].includes(t);
                  return (
                    <td key={t} className={on !== orig.required_docs[ct].includes(t) ? "changed" : ""}>
                      <input type="checkbox" aria-label={`${ct} requires ${t}`} checked={on} onChange={() => toggleDoc(ct, t)} />
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table></div>
      </section>

      <section className="section">
        <h2>Scoring</h2>
        <div className="panel panel-pad scoring-grid">
          {SEVERITIES.map((s) => (
            <label key={s} className={`field${mark(form.weights[s], orig.weights[s])}`}>
              Points for {s.toLowerCase()}
              <input type="number" min={0} max={100} value={form.weights[s]} onChange={(e) => setWeight(s, e.target.value)} />
            </label>
          ))}
          <label className={`field${mark(form.review_from, orig.review_from)}`}>
            Send to review from
            <input type="number" min={1} max={100} value={form.review_from} onChange={(e) => setTop("review_from", e.target.value)} />
          </label>
          <label className={`field${mark(form.high_from, orig.high_from)}`}>
            High risk from
            <input type="number" min={1} max={100} value={form.high_from} onChange={(e) => setTop("high_from", e.target.value)} />
          </label>
        </div>
      </section>

      <div className="panel panel-pad save-bar">
        <label className="field" style={{ flex: "1 1 320px" }}>
          Reason for the change (shown in the history)
          <input value={note} onChange={(e) => setNote(e.target.value)} maxLength={300}
                 placeholder="For example: Policy update, claims must be reported within 15 days" />
        </label>
        <button className="btn primary" disabled={busy || !changed || note.trim().length < 3} onClick={save}>
          {busy ? "Saving…" : "Save as new version"}
        </button>
        <button className="btn" disabled={busy || !changed} onClick={() => setForm(clone(orig))}>Discard changes</button>
        {changed && <span className="small" style={{ flexBasis: "100%" }}>Unsaved changes are highlighted.</span>}
      </div>

      <section className="section">
        <h2>Apply to open claims</h2>
        <div className="panel panel-pad">
          <p className="small muted" style={{ marginBottom: 10 }}>Re-verifies every claim that has no reviewer decision yet,
            under the active rule set. Decided claims keep the version they were decided under.</p>
          <button className="btn" disabled={busy || rv?.running} onClick={reverify}>
            {rv?.running ? <><span className="spinner" /> Re-verifying {rv.done} of {rv.total}…</> : "Re-verify open claims"}
          </button>
          {rv && !rv.running && (
            <p className="small" style={{ marginTop: 8 }}>
              Re-verified {rv.done} claim{rv.done === 1 ? "" : "s"} under v{rv.version}; {rv.changed} changed score or status.
            </p>
          )}
        </div>
      </section>

      <section className="section">
        <h2>Version history</h2>
        <div className="table-wrap"><table>
          <thead><tr><th>Version</th><th>What changed</th><th>Reason</th><th>By</th><th>When</th><th /></tr></thead>
          <tbody>
            {d.history.map((h) => (
              <tr key={h.version}>
                <td><strong>v{h.version}</strong></td>
                <td className="small">{h.changes.length ? h.changes.join(" · ") : "Tuned defaults"}</td>
                <td className="small">{h.note}</td>
                <td className="small">{h.created_by}</td>
                <td className="small">{fmtTime(h.created_at)}</td>
                <td>{h.is_active ? <span className="pill">Active</span>
                  : <button className="btn" disabled={busy} onClick={() => activate(h.version)}>Activate</button>}</td>
              </tr>
            ))}
          </tbody>
        </table></div>
      </section>
    </>
  );
}
