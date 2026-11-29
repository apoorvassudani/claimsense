import { useRef, useState } from "react";
import { api } from "../api.js";
import { DOC_TYPES } from "../format.js";

const ACCEPT = [".txt", ".pdf", ".md", ".png", ".jpg", ".jpeg"];
const MAX_FILES = 10;
const MAX_BYTES = 5 * 1024 * 1024;

// Several documents at once: drop or pick up to 10 files; each is uploaded and its type detected automatically.
// Files go one after another so every file shows its own progress; one bad file doesn't stop the rest.
export default function BatchUpload({ claimId, onUploaded, disabled }) {
  const [items, setItems] = useState([]);
  const [busy, setBusy] = useState(false);
  const [over, setOver] = useState(false);
  const input = useRef(null);

  function add(fileList) {
    const incoming = [...fileList].map((file) => {
      const ext = "." + (file.name.split(".").pop() || "").toLowerCase();
      let status = "waiting", message = "";
      if (!ACCEPT.includes(ext)) { status = "failed"; message = `Unsupported file type (${ext})`; }
      else if (file.size > MAX_BYTES) { status = "failed"; message = "Larger than 5 MB"; }
      return { id: `${file.name}-${file.size}-${file.lastModified}`, file, status, message, doc: null };
    });
    setItems((cur) => {
      const seen = new Set(cur.map((i) => i.id));
      return [...cur, ...incoming.filter((i) => !seen.has(i.id))].slice(0, MAX_FILES);
    });
  }

  const update = (id, patch) => setItems((cur) => cur.map((i) => (i.id === id ? { ...i, ...patch } : i)));
  const waiting = items.filter((i) => i.status === "waiting");

  async function uploadAll() {
    setBusy(true);
    for (const item of waiting) {
      update(item.id, { status: "uploading" });
      try {
        const doc = await api.upload(claimId, "AUTO", item.file);
        update(item.id, doc.suspicious
          ? { status: "flagged", doc, message: "Contains text that tries to instruct the AI. It won't be sent to the AI; a reviewer will check it." }
          : { status: "done", doc });
        onUploaded(doc);
      } catch (err) {
        update(item.id, { status: err.status === 409 ? "skipped" : "failed", message: err.message });
      }
    }
    setBusy(false);
  }

  const label = { waiting: "Waiting", uploading: "Reading…", done: "Done", failed: "Failed", skipped: "Skipped",
                  flagged: "Flagged" };
  return (
    <div>
      <div
        className={`dropzone${over ? " over" : ""}`}
        onDragOver={(e) => { e.preventDefault(); setOver(true); }}
        onDragLeave={() => setOver(false)}
        onDrop={(e) => { e.preventDefault(); setOver(false); add(e.dataTransfer.files); }}
        onClick={() => input.current?.click()}
        role="button" tabIndex={0}
        onKeyDown={(e) => (e.key === "Enter" || e.key === " ") && input.current?.click()}
      >
        <strong>Drop the claim's documents here</strong> or click to choose
        <span className="small muted" style={{ display: "block", marginTop: 4 }}>
          Up to {MAX_FILES} files at once: .txt, .pdf, .md, or scans/photos (.png, .jpg), each up to 5 MB.
          Document types are detected automatically.
        </span>
        <input ref={input} type="file" multiple accept={ACCEPT.join(",")} hidden
               onChange={(e) => { add(e.target.files); e.target.value = ""; }} />
      </div>

      {items.length > 0 && (
        <table className="batch-list" style={{ marginTop: 12 }}>
          <thead><tr><th>File</th><th>Detected type</th><th>Status</th></tr></thead>
          <tbody>
            {items.map((i) => (
              <tr key={i.id}>
                <td>{i.file.name}</td>
                <td>{i.doc ? DOC_TYPES[i.doc.doc_type] : "—"}</td>
                <td className={`st-${i.status}`}>
                  {i.status === "uploading" && <span className="spinner" />} {label[i.status]}
                  {i.message && <span className="small muted" style={{ display: "block" }}>{i.message}</span>}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}

      <div className="btn-row" style={{ marginTop: 12 }}>
        <button className="btn primary" type="button" onClick={uploadAll} disabled={disabled || busy || !waiting.length}>
          {busy ? "Uploading…" : `Upload ${waiting.length || ""} file${waiting.length === 1 ? "" : "s"}`.replace("  ", " ")}
        </button>
        {items.length > 0 && !busy && (
          <button className="btn" type="button" onClick={() => setItems([])}>Clear list</button>
        )}
      </div>
    </div>
  );
}
