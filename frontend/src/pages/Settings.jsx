import { useState } from "react";
import { api, useApi } from "../api.js";
import { ErrorState, Loading } from "../components/States.jsx";
import { fmtTime } from "../format.js";

export default function Settings() {
  const sim = useApi(() => api.simulation(), []);
  const [choice, setChoice] = useState(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const [saved, setSaved] = useState(false);

  if (sim.error) return <ErrorState error={sim.error} onRetry={sim.reload} />;
  if (!sim.data) return <Loading />;
  const current = sim.data.mode;
  const selected = choice ?? current;

  async function apply(mode) {
    setBusy(true); setError(null); setSaved(false);
    try {
      await api.setSimulation(mode);
      await sim.reload(true);
      setChoice(null); setSaved(true);
      window.dispatchEvent(new Event("claimsense:simulation-changed"));
    } catch (err) { setError(err); } finally { setBusy(false); }
  }

  return (
    <>
      <div className="page-head"><div>
        <h1>Settings</h1>
        <p className="sub">Failure simulation makes AI calls fail on purpose, to show in a live demo how ClaimSense
          records failures, raises alerts and keeps claim data intact.</p>
      </div></div>

      <section className="section">
        <h2>Failure simulation</h2>
        <div className="panel panel-pad">
          {sim.data.modes.map((m) => (
            <label key={m.mode} className={`sim-option${selected === m.mode ? " active" : ""}`}>
              <input type="radio" name="sim" checked={selected === m.mode} onChange={() => setChoice(m.mode)} />
              <span>
                <strong>{m.label.split(":")[0]}</strong>
                <span className="small muted" style={{ display: "block" }}>{(() => {
                  const d = m.label.split(":").slice(1).join(":").trim();
                  return d.charAt(0).toUpperCase() + d.slice(1);
                })()}</span>
              </span>
              {current === m.mode && <span className="small" style={{ marginLeft: "auto", fontWeight: 600 }}>Current</span>}
            </label>
          ))}
          <div style={{ display: "flex", gap: 10, marginTop: 14, flexWrap: "wrap", alignItems: "center" }}>
            <button className="btn primary" disabled={busy || selected === current} onClick={() => apply(selected)}>
              {busy ? "Applying…" : "Apply"}
            </button>
            {current && <button className="btn" disabled={busy} onClick={() => apply("")}>Back to normal</button>}
            {saved && <span className="small">Saved. It applies to the next AI call.</span>}
          </div>
          {error && <div style={{ marginTop: 10 }}><ErrorState error={error} /></div>}
          {sim.data.updated_by && (
            <p className="small muted" style={{ marginTop: 12 }}>
              Last changed by {sim.data.updated_by} at {fmtTime(sim.data.updated_at)}. Every change is recorded in the audit log.
            </p>
          )}
        </div>
        <p className="small muted" style={{ marginTop: 10 }}>
          Demo: choose Timeout → Apply → run verification on a claim → open Monitoring to see the failed call, the error
          cause and the alert → Back to normal → run verification again and the document is read.
        </p>
      </section>
    </>
  );
}
