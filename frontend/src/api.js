const API_BASE = import.meta.env.VITE_API_BASE_URL || "";

async function requestJson(url, options = {}) {
  const res = await fetch(`${API_BASE}${url}`, {
    credentials: "include",
    ...options,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(data.error || `Request failed with status ${res.status}`);
    err.status = res.status;
    throw err;
  }
  return data;
}

export const api = {
  health: () => requestJson("/api/health"),
  me: () => requestJson("/api/auth/me"),
  login: (email, password) =>
    requestJson("/api/auth/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password }),
    }),
  register: (name, email, password) =>
    requestJson("/api/auth/register", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ name, email, password }),
    }),
  logout: () => requestJson("/api/auth/logout", { method: "POST" }),
  listCases: () => requestJson("/api/upload/cases"),
  createCase: (title, description) =>
    requestJson("/api/upload/cases", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title, description }),
    }),
  deleteCase: (caseId) =>
    requestJson(`/api/upload/cases/${caseId}`, { method: "DELETE" }),
  createDemoCase: () =>
    requestJson("/api/upload/demo", { method: "POST" }),
  uploadEvidence: async (caseId, files) => {
    const fd = new FormData();
    if (caseId) fd.append("case_id", caseId);
    for (const f of files) {
      fd.append("files", f);
    }
    return requestJson("/api/upload/evidence", { method: "POST", body: fd });
  },
  processCase: (caseId, witnessTranscript = "", force = false) =>
    requestJson(`/api/process/case/${caseId}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ witness_transcript: witnessTranscript, force }),
    }),
  getResults: (caseId) => requestJson(`/api/results/${caseId}`),
  getPdfReportUrl: (caseId) => `${API_BASE}/api/results/${caseId}/report/pdf`,
  resolveMediaUrl: (relUrl) => (relUrl ? `${API_BASE}${relUrl}` : ""),
  sendChatMessage: (caseId, message, mode = "all") =>
    requestJson(`/api/chat/${caseId}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message, mode }),
    }),
  clearChat: (caseId) =>
    requestJson(`/api/chat/${caseId}`, { method: "DELETE" }),
  submitContact: (payload) =>
    requestJson("/api/contact", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    }),
};
