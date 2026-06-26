import { useMemo, useState } from "react";
import {
  bookings as allBookings, events as allEvents, prUsers as seedUsers,
  incassiSettimana, kpis, appUsers, checkins, prives, payments, cityStats,
  venditePerCategoria, cities,
  type Booking, type EventItem, type PrUser, type Role,
} from "./data";

type Page =
  | "dashboard" | "statistiche" | "prenotazioni" | "serate" | "pr"
  | "presenze" | "utenti" | "prive" | "pagamenti" | "notifiche" | "locali" | "citta";

export function App() {
  const [authed, setAuthed] = useState(false);
  if (!authed) return <Login onLogin={() => setAuthed(true)} />;
  return <Shell />;
}

/* ─────────────────────────── Login ─────────────────────────── */
function Login({ onLogin }: { onLogin: () => void }) {
  const [email, setEmail] = useState("ceo@nox.app");
  const [pwd, setPwd] = useState("");
  return (
    <div className="login">
      <div className="login-card">
        <div className="brand-mark">🌙</div>
        <h1>NOX <span className="muted">Manager</span></h1>
        <p className="muted">Pannello CEO · founder. Accesso riservato.</p>
        <label>Email</label>
        <input value={email} onChange={(e) => setEmail(e.target.value)} />
        <label>Password</label>
        <input type="password" value={pwd} onChange={(e) => setPwd(e.target.value)} placeholder="••••••••" />
        <button className="btn primary" onClick={onLogin}>Entra</button>
        <p className="hint">Demo: clicca Entra. In produzione → login Firebase (solo admin).</p>
      </div>
    </div>
  );
}

/* ─────────────────────────── Shell ─────────────────────────── */
function Shell() {
  const [page, setPage] = useState<Page>("dashboard");
  const [users, setUsers] = useState<PrUser[]>(seedUsers);

  const nav: { id: Page; label: string; icon: string; section?: string }[] = [
    { id: "dashboard", label: "Dashboard", icon: "📊" },
    { id: "statistiche", label: "Statistiche", icon: "📈" },
    { id: "prenotazioni", label: "Prenotazioni", icon: "🎟️", section: "Gestione" },
    { id: "serate", label: "Serate", icon: "🪩" },
    { id: "prive", label: "Privé", icon: "🥂" },
    { id: "pagamenti", label: "Pagamenti", icon: "💶" },
    { id: "pr", label: "PR & Ruoli", icon: "📢", section: "Community" },
    { id: "utenti", label: "Utenti", icon: "👥" },
    { id: "presenze", label: "Presenze live", icon: "🔥" },
    { id: "notifiche", label: "Notifiche", icon: "🔔" },
    { id: "locali", label: "Locali", icon: "📍", section: "Network" },
    { id: "citta", label: "Città", icon: "🌍" },
  ];

  return (
    <div className="app">
      <aside className="sidebar">
        <div className="logo"><span className="dot">🌙</span> NOX <small>Manager</small></div>
        <nav>
          {nav.map((n) => (
            <div key={n.id}>
              {n.section && <div className="nav-section">{n.section}</div>}
              <button className={"navitem" + (page === n.id ? " active" : "")} onClick={() => setPage(n.id)}>
                <span>{n.icon}</span> {n.label}
              </button>
            </div>
          ))}
        </nav>
        <div className="who">
          <div className="avatar">👑</div>
          <div>
            <b>CEO / Founder</b>
            <div className="muted small">admin</div>
          </div>
        </div>
      </aside>

      <main className="content">
        <header className="topbar">
          <h2>{nav.find((n) => n.id === page)!.label}</h2>
          <div className="search">🔍 <input placeholder="Cerca…" /></div>
        </header>
        {page === "dashboard" && <Dashboard />}
        {page === "statistiche" && <Statistiche />}
        {page === "prenotazioni" && <Prenotazioni rows={allBookings} />}
        {page === "serate" && <Serate rows={allEvents} />}
        {page === "prive" && <PriveList />}
        {page === "pagamenti" && <Pagamenti />}
        {page === "pr" && <PrRoles users={users} setUsers={setUsers} />}
        {page === "utenti" && <Utenti />}
        {page === "presenze" && <Presenze />}
        {page === "notifiche" && <Notifiche />}
        {page === "locali" && <Locali />}
        {page === "citta" && <Citta />}
      </main>
    </div>
  );
}

/* ─────────────────────────── Dashboard ─────────────────────────── */
function Dashboard() {
  const k = kpis();
  return (
    <>
      <div className="kpis">
        <Kpi label="Incasso" value={`€${k.incasso.toLocaleString("it")}`} delta="+18%" />
        <Kpi label="Biglietti venduti" value={`${k.biglietti}`} delta="+9%" />
        <Kpi label="Prenotazioni" value={`${k.prenotazioni}`} delta="+12%" />
        <Kpi label="Serate attive" value={`${k.serate}`} delta="" />
        <Kpi label="PR attivi" value={`${k.pr}`} delta="" />
      </div>

      <div className="grid2">
        <div className="card">
          <div className="card-h"><b>Incassi · ultima settimana</b><span className="muted small">€</span></div>
          <Chart data={incassiSettimana} />
        </div>
        <div className="card">
          <div className="card-h"><b>Ultime prenotazioni</b></div>
          {allBookings.slice(0, 5).map((b) => (
            <div key={b.id} className="mini-row">
              <div>
                <b>{b.user}</b>
                <div className="muted small">{b.event}</div>
              </div>
              <div className="amount">€{b.total}</div>
            </div>
          ))}
        </div>
      </div>
    </>
  );
}

function Kpi({ label, value, delta }: { label: string; value: string; delta: string }) {
  return (
    <div className="card kpi">
      <div className="muted small">{label}</div>
      <div className="kpi-v">{value}</div>
      {delta && <div className="kpi-d">{delta} vs settimana scorsa</div>}
    </div>
  );
}

function Chart({ data }: { data: { g: string; v: number }[] }) {
  const max = Math.max(...data.map((d) => d.v));
  return (
    <div className="chart">
      {data.map((d) => (
        <div key={d.g} className="bar-col">
          <div className="bar" style={{ height: `${(d.v / max) * 140 + 8}px` }} title={`€${d.v}`} />
          <span className="muted small">{d.g}</span>
        </div>
      ))}
    </div>
  );
}

/* ─────────────────────────── Prenotazioni ─────────────────────────── */
function Prenotazioni({ rows }: { rows: Booking[] }) {
  return (
    <div className="card">
      <table>
        <thead>
          <tr><th>Cliente</th><th>Serata</th><th>Tipo</th><th>Qtà</th><th>Totale</th><th>Codice</th><th>Stato</th></tr>
        </thead>
        <tbody>
          {rows.map((b) => (
            <tr key={b.id}>
              <td><b>{b.user}</b></td>
              <td>{b.event}<div className="muted small">{b.venue}</div></td>
              <td>{b.type}</td>
              <td>{b.qty}</td>
              <td><b>€{b.total}</b></td>
              <td><code>{b.code}</code></td>
              <td><span className={"pill " + statusClass(b.status)}>{b.status}</span></td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/* ─────────────────────────── Serate (modifica/cancella) ─────────────────────────── */
function Serate({ rows }: { rows: EventItem[] }) {
  const [list, setList] = useState<EventItem[]>(rows);

  const del = (id: string) => {
    const e = list.find((x) => x.id === id);
    if (confirm(`Cancellare "${e?.title}"? La serata sparirà dall'app.`)) {
      setList(list.filter((x) => x.id !== id));
    }
  };
  const edit = (id: string) => {
    const e = list.find((x) => x.id === id)!;
    const title = prompt("Titolo serata", e.title);
    if (title === null) return;
    const venue = prompt("Locale", e.venue) ?? e.venue;
    setList(list.map((x) => (x.id === id ? { ...x, title: title || x.title, venue } : x)));
  };
  const setStatus = (id: string, status: EventItem["status"]) =>
    setList(list.map((x) => (x.id === id ? { ...x, status } : x)));

  return (
    <>
      <div className="card info">✏️ Modifica o ❌ cancella le serate non veritiere: la modifica si riflette nell'app in tempo reale (con Firebase collegato).</div>
      <div className="card">
        <table>
          <thead>
            <tr><th>Serata</th><th>Locale</th><th>Città</th><th>Data</th><th>Categoria</th><th>PR</th><th>Prezzo</th><th>Stato</th><th>Azioni</th></tr>
          </thead>
          <tbody>
            {list.map((e) => (
              <tr key={e.id}>
                <td><b>{e.title}</b></td>
                <td>{e.venue}<div className="muted small">{e.address}</div></td>
                <td>{e.city}</td>
                <td>{new Date(e.date).toLocaleString("it", { day: "2-digit", month: "short", hour: "2-digit", minute: "2-digit" })}</td>
                <td>{e.category}</td>
                <td>{e.pr}</td>
                <td>€{e.priceMin}–{e.priceMax}</td>
                <td>
                  <select className="inp sel" value={e.status} onChange={(ev) => setStatus(e.id, ev.target.value as EventItem["status"])}>
                    <option value="live">live</option>
                    <option value="draft">draft</option>
                    <option value="ended">ended</option>
                  </select>
                </td>
                <td className="actions">
                  <button className="btn ghost sm" onClick={() => edit(e.id)}>✏️</button>
                  <button className="btn danger sm" onClick={() => del(e.id)}>🗑️</button>
                </td>
              </tr>
            ))}
            {list.length === 0 && <tr><td colSpan={9} className="muted" style={{ textAlign: "center", padding: 24 }}>Nessuna serata.</td></tr>}
          </tbody>
        </table>
      </div>
    </>
  );
}

/* ─────────────────────────── PR & Ruoli ─────────────────────────── */
function PrRoles({ users, setUsers }: { users: PrUser[]; setUsers: (u: PrUser[]) => void }) {
  const setRole = (id: string, role: Role) => setUsers(users.map((u) => (u.id === id ? { ...u, role } : u)));
  return (
    <>
      <div className="card info">
        <b>Solo tu (CEO) concedi il potere PR.</b> Promuovi un account a <b>PR</b> e nell'app NOX
        di quella persona si sblocca “Pubblica serata”. Con Firebase: cambia <code>profiles/&#123;uid&#125;.role</code> e l'app reagisce in tempo reale.
      </div>
      <div className="card">
        <table>
          <thead>
            <tr><th>Utente</th><th>Email</th><th>Città</th><th>Serate</th><th>Ruolo</th><th>Azioni</th></tr>
          </thead>
          <tbody>
            {users.map((u) => (
              <tr key={u.id}>
                <td><b>{u.name}</b></td>
                <td className="muted">{u.email}</td>
                <td>{u.city}</td>
                <td>{u.eventsPublished}</td>
                <td><span className={"pill " + (u.role === "admin" ? "admin" : u.role === "pr" ? "ok" : "muted-pill")}>{u.role}</span></td>
                <td>
                  {u.role === "admin" ? <span className="muted small">—</span> : u.role === "pr" ? (
                    <button className="btn ghost" onClick={() => setRole(u.id, "user")}>Revoca PR</button>
                  ) : (
                    <button className="btn primary sm" onClick={() => setRole(u.id, "pr")}>Promuovi a PR</button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}

/* ─────────────────────────── Locali ─────────────────────────── */
function Locali() {
  const venues = useMemo(() => {
    const map = new Map<string, { city: string; n: number }>();
    allEvents.forEach((e) => {
      const cur = map.get(e.venue) ?? { city: e.city, n: 0 };
      cur.n++; map.set(e.venue, cur);
    });
    return [...map.entries()];
  }, []);
  return (
    <div className="cards">
      {venues.map(([name, v]) => (
        <div key={name} className="card venue">
          <div className="venue-emoji">📍</div>
          <b>{name}</b>
          <div className="muted small">{v.city}</div>
          <div className="pill ok">{v.n} serate</div>
        </div>
      ))}
    </div>
  );
}

/* ─────────────────────────── Statistiche ─────────────────────────── */
function Statistiche() {
  const k = kpis();
  const totUsers = cityStats.reduce((s, c) => s + c.users, 0);
  return (
    <>
      <div className="kpis">
        <Kpi label="Utenti totali" value={totUsers.toLocaleString("it")} delta="+6%" />
        <Kpi label="Incasso mese" value="€107.300" delta="+22%" />
        <Kpi label="Tasso conversione" value="7,8%" delta="+1,2%" />
        <Kpi label="Check-in oggi" value="2.042" delta="+14%" />
        <Kpi label="Privé aperti" value={`${prives.length}`} delta="" />
      </div>
      <div className="grid2">
        <div className="card">
          <div className="card-h"><b>Vendite per categoria</b><span className="muted small">biglietti</span></div>
          <Chart data={venditePerCategoria} />
        </div>
        <div className="card">
          <div className="card-h"><b>Incasso per città</b></div>
          {cityStats.map((c) => {
            const max = Math.max(...cityStats.map((x) => x.incasso));
            return (
              <div key={c.city} className="bar-row">
                <span>{c.city}</span>
                <div className="bar-track"><div className="bar-fill" style={{ width: `${(c.incasso / max) * 100}%` }} /></div>
                <b>€{(c.incasso / 1000).toFixed(1)}k</b>
              </div>
            );
          })}
        </div>
      </div>
    </>
  );
}

/* ─────────────────────────── Presenze live ─────────────────────────── */
function Presenze() {
  return (
    <>
      <div className="card info">🔥 <b>Presenze in tempo reale</b> — dai check-in dell'app. Più persone fanno check-in, più sale l'affollamento del locale.</div>
      <div className="cards">
        {checkins.map((c) => {
          const cls = c.level >= 80 ? "ok" : c.level >= 55 ? "wait" : "muted-pill";
          return (
            <div key={c.venue} className="card venue">
              <div className="venue-emoji">📍</div>
              <b>{c.venue}</b>
              <div className="muted small">{c.city}</div>
              <div className="bar-track" style={{ marginTop: 8 }}><div className="bar-fill" style={{ width: `${c.level}%` }} /></div>
              <div style={{ marginTop: 8 }}><span className={"pill " + cls}>{c.peopleNow} persone ora · {c.level}%</span></div>
            </div>
          );
        })}
      </div>
    </>
  );
}

/* ─────────────────────────── Utenti ─────────────────────────── */
function Utenti() {
  return (
    <div className="card">
      <table>
        <thead><tr><th>Utente</th><th>Città</th><th>Età</th><th>Iscritto</th><th>Nottate</th><th>Verifica</th></tr></thead>
        <tbody>
          {appUsers.map((u) => (
            <tr key={u.id}>
              <td><b>{u.name}</b></td>
              <td>{u.city}</td>
              <td>{u.age}</td>
              <td>{new Date(u.joined).toLocaleDateString("it")}</td>
              <td><b>{u.nights}</b></td>
              <td>{u.verified ? <span className="pill ok">verificato</span> : <span className="pill muted-pill">no</span>}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/* ─────────────────────────── Privé ─────────────────────────── */
function PriveList() {
  return (
    <div className="cards">
      {prives.map((p) => (
        <div key={p.id} className="card">
          <b>{p.title}</b>
          <div className="muted small">{p.venue} · {p.city} · {p.when}</div>
          <div style={{ margin: "8px 0" }}><span className="pill ok">{p.spotsTaken}/{p.spotsTotal} posti</span></div>
          <div className="muted small">Host: {p.host}</div>
          <div className="muted small" style={{ marginTop: 6 }}>Requisiti: {p.requirements}</div>
        </div>
      ))}
    </div>
  );
}

/* ─────────────────────────── Pagamenti ─────────────────────────── */
function Pagamenti() {
  const inAttesa = payments.filter((p) => p.status === "in attesa").reduce((s, p) => s + p.amount, 0);
  return (
    <>
      <div className="kpis" style={{ gridTemplateColumns: "repeat(3,1fr)" }}>
        <Kpi label="Incassato" value="€8.140" delta="" />
        <Kpi label="Da pagare a locali/PR" value={`€${inAttesa.toLocaleString("it")}`} delta="" />
        <Kpi label="Commissione NOX (10%)" value="€814" delta="" />
      </div>
      <div className="card">
        <table>
          <thead><tr><th>Beneficiario</th><th>Tipo</th><th>Importo</th><th>Data</th><th>Stato</th><th></th></tr></thead>
          <tbody>
            {payments.map((p) => (
              <tr key={p.id}>
                <td><b>{p.to}</b></td>
                <td>{p.type}</td>
                <td><b>€{p.amount.toLocaleString("it")}</b></td>
                <td>{new Date(p.date).toLocaleDateString("it")}</td>
                <td><span className={"pill " + (p.status === "pagato" ? "ok" : "wait")}>{p.status}</span></td>
                <td>{p.status === "in attesa" && <button className="btn primary sm">Paga</button>}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}

/* ─────────────────────────── Notifiche ─────────────────────────── */
function Notifiche() {
  const [target, setTarget] = useState("Tutti");
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [sent, setSent] = useState(false);
  return (
    <div className="grid2">
      <div className="card">
        <div className="card-h"><b>Invia notifica push</b></div>
        <label className="lbl">Destinatari</label>
        <select value={target} onChange={(e) => setTarget(e.target.value)} className="inp">
          <option>Tutti</option>
          {cities.map((c) => <option key={c}>{c}</option>)}
          <option>Solo PR</option>
        </select>
        <label className="lbl">Titolo</label>
        <input className="inp" value={title} onChange={(e) => setTitle(e.target.value)} placeholder="Es. Stasera al Rooftop 🔥" />
        <label className="lbl">Messaggio</label>
        <textarea className="inp" rows={3} value={body} onChange={(e) => setBody(e.target.value)} placeholder="Testo della notifica…" />
        <button className="btn primary" onClick={() => setSent(true)}>Invia a {target}</button>
        {sent && <p className="pill ok" style={{ marginTop: 12, display: "inline-block" }}>Notifica inviata ✓</p>}
      </div>
      <div className="card">
        <div className="card-h"><b>Inviate di recente</b></div>
        {[["🔥 Serata in tendenza", "Tutti · Catania", "2h fa"], ["🥂 Nuovo privé", "Gallipoli", "5h fa"], ["📢 Lista aperta", "Solo PR", "ieri"]].map((n, i) => (
          <div key={i} className="mini-row">
            <div><b>{n[0]}</b><div className="muted small">{n[1]}</div></div>
            <div className="muted small">{n[2]}</div>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ─────────────────────────── Città ─────────────────────────── */
function Citta() {
  return (
    <div className="card">
      <table>
        <thead><tr><th>Città</th><th>Utenti</th><th>Serate</th><th>Incasso</th><th>Stato</th></tr></thead>
        <tbody>
          {cityStats.map((c) => (
            <tr key={c.city}>
              <td><b>{c.city}</b></td>
              <td>{c.users.toLocaleString("it")}</td>
              <td>{c.events}</td>
              <td><b>€{c.incasso.toLocaleString("it")}</b></td>
              <td><span className="pill ok">attiva</span></td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

function statusClass(s: Booking["status"]) {
  return s === "confermata" ? "ok" : s === "in attesa" ? "wait" : "muted-pill";
}
