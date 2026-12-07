// ============================================================================
// CUBIK ADMIN — CAMADA GRÁFICA (MODO DEMONSTRAÇÃO)
// ----------------------------------------------------------------------------
// Este ficheiro controla apenas a interface visual por enquanto.
// Quando ligares ao Firebase, substitui `casesData` pela leitura da coleção
// do Firestore / Realtime Database e liga as funções marcadas com TODO.
// ============================================================================

const casesData = [
    {
        id: "CBK-2026-041",
        name: "Ana M. (Pseudónimo)",
        concelho: "Porto",
        risk: "critico",
        riskScore: "82%",
        status: "novo",
        date: "07/12/2026 • 14:15",
        contact: "Contacto apenas via SMS seguro",
        source: "App Cubik (Cofre)",
        summary: "Relata escalada recente de ameaças verbais, controlo constante do telemóvel e tentativa de impedimento de sair de casa. Pediu orientação discreta sobre acolhimento.",
        evidences: [
            "📷 3 fotografias encriptadas",
            "🎙️ 1 gravação áudio (01:42)",
            "📝 Registo do questionário (82%)"
        ],
        notes: [
            { text: "Caso recebido com sinalização vermelha automática. Aguarda primeiro contacto da técnica de apoio.", author: "Sistema • 07/12 14:15" }
        ]
    },
    {
        id: "CBK-2026-040",
        name: "Caso Anónimo #040",
        concelho: "Vila Nova de Gaia",
        risk: "critico",
        riskScore: "76%",
        status: "acompanhamento",
        date: "06/12/2026 • 21:40",
        contact: "91• ••• 219 (Ligar das 09h às 12h)",
        source: "Questionário Web",
        summary: "Indicou histórico de agressão física e intimidação recorrente. Mantém contacto com familiar de confiança em Gaia e pretende preparar plano de saída.",
        evidences: [
            "📝 Questionário Completo",
            "📍 Pedido de rota para Gaia Protege+"
        ],
        notes: [
            { text: "Primeiro contacto telefónico efetuado com sucesso. Pessoa orientada para preparar mala de emergência.", author: "Técnica Sofia • 07/12 10:10" }
        ]
    },
    {
        id: "CBK-2026-039",
        name: "Beatriz S.",
        concelho: "Porto",
        risk: "moderado",
        riskScore: "48%",
        status: "encaminhado",
        date: "05/12/2026 • 16:05",
        contact: "beatriz.seguro@exemplo.pt",
        source: "Portal Web",
        summary: "Situação de controlo financeiro e isolamento familiar progressivo. Sem agressão física reportada, mas elevado desgaste psicológico.",
        evidences: [
            "💬 Capturas de mensagens guardadas",
            "📝 Diário de 4 ocorrências"
        ],
        notes: [
            { text: "Encaminhada para atendimento presencial no Gabinete APAV Porto.", author: "Equipa Cubik • 06/12 11:40" }
        ]
    },
    {
        id: "CBK-2026-038",
        name: "Familiar de Vítima #038",
        concelho: "Maia",
        risk: "moderado",
        riskScore: "43%",
        status: "novo",
        date: "05/12/2026 • 11:20",
        contact: "93• ••• 840",
        source: "Questionário (Para Alguém)",
        summary: "Irmã preocupada após notar hematomas inexplicados e afastamento súbito da família nas últimas semanas.",
        evidences: [
            "📝 Avaliação externa preenchida"
        ],
        notes: [
            { text: "Enviar guia de abordagem segura para familiares.", author: "Triagem • 05/12 12:00" }
        ]
    },
    {
        id: "CBK-2026-037",
        name: "Inês R.",
        concelho: "Porto",
        risk: "ligeiro",
        riskScore: "22%",
        status: "acompanhamento",
        date: "03/12/2026 • 19:50",
        contact: "Contacto por email seguro",
        source: "Portal Web",
        summary: "Procurou esclarecimentos sobre sinais iniciais de ciúme excessivo e vigilância nas redes sociais.",
        evidences: [
            "📝 Questionário (22%)"
        ],
        notes: [
            { text: "Partilhados contactos de aconselhamento preventivo e recursos informativos.", author: "Equipa Cubik • 04/12 09:30" }
        ]
    },
    {
        id: "CBK-2026-036",
        name: "Carla D.",
        concelho: "Matosinhos",
        risk: "moderado",
        riskScore: "51%",
        status: "resolvido",
        date: "01/12/2026 • 15:10",
        contact: "Acompanhamento concluído",
        source: "App Cubik (Cofre)",
        summary: "Apoio articulado com o Centro 'Primeiro Passo' da Cruz Vermelha de Matosinhos e apoio jurídico inicial.",
        evidences: [
            "📄 Relatório de encaminhamento",
            "🔒 Provas exportadas pela própria"
        ],
        notes: [
            { text: "Pessoa já em segurança e acompanhada presencialmente pela CVP Matosinhos.", author: "Técnica Sofia • 04/12 17:15" }
        ]
    }
];

let activeCaseId = null;

function escapeHtml(value) {
    return String(value ?? "")
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#39;");
}

// Rótulos visuais
const RISK_LABELS = {
    critico: { text: "Crítico", cls: "pill-critical" },
    moderado: { text: "Moderado", cls: "pill-moderate" },
    ligeiro: { text: "Ligeiro", cls: "pill-low" }
};

const STATUS_LABELS = {
    novo: { text: "Novo", cls: "status-novo" },
    acompanhamento: { text: "Em Acompanhamento", cls: "status-acompanhamento" },
    encaminhado: { text: "Encaminhado", cls: "status-encaminhado" },
    resolvido: { text: "Resolvido", cls: "status-resolvido" }
};

const VIEW_META = {
    dashboard: {
        title: "Visão Geral",
        subtitle: "Acompanhamento de pedidos e casos registados na plataforma"
    },
    cases: {
        title: "Todos os Casos",
        subtitle: "Lista completa com filtros visuais e ficha de cada processo"
    },
    urgent: {
        title: "Alertas Críticos",
        subtitle: "Casos sinalizados com perigo elevado ou necessidade de contacto imediato"
    },
    firebase: {
        title: "Ligação Firebase",
        subtitle: "Espaço preparado para ligares à tua base de dados na próxima etapa"
    }
};

// Trocar entre secções do painel
function switchView(viewName, btnEl) {
    document.querySelectorAll(".view-panel").forEach(panel => panel.classList.remove("active"));
    const target = document.getElementById("view-" + viewName);
    if (target) target.classList.add("active");

    document.querySelectorAll(".nav-item").forEach(item => item.classList.remove("active"));
    if (btnEl) btnEl.classList.add("active");

    const meta = VIEW_META[viewName];
    if (meta) {
        document.getElementById("topbar-title").textContent = meta.title;
        document.getElementById("topbar-subtitle").textContent = meta.subtitle;
    }

    // Fechar sidebar em ecrãs pequenos
    document.getElementById("sidebar").classList.remove("open");
}

function toggleSidebar() {
    document.getElementById("sidebar").classList.toggle("open");
}

// Renderizar KPIs e contadores
function updateCounters() {
    const total = casesData.length;
    const critical = casesData.filter(c => c.risk === "critico").length;
    const newCount = casesData.filter(c => c.status === "novo").length;
    const resolved = casesData.filter(c => c.status === "encaminhado" || c.status === "resolvido").length;

    document.getElementById("kpi-total").textContent = total;
    document.getElementById("kpi-critical").textContent = critical;
    document.getElementById("kpi-new").textContent = newCount;
    document.getElementById("kpi-resolved").textContent = resolved;

    document.getElementById("nav-total-count").textContent = total;
    document.getElementById("nav-urgent-count").textContent = critical;
}

// Renderizar cartões prioritários (Dashboard e Vista Críticos)
function renderPriorityLists() {
    const dashboardList = document.getElementById("dashboard-priority-list");
    const urgentList = document.getElementById("urgent-only-list");

    const urgentCases = casesData.filter(c => c.risk === "critico" || c.status === "novo");
    const criticalOnly = casesData.filter(c => c.risk === "critico");

    dashboardList.innerHTML = urgentCases.slice(0, 4).map(buildUrgentCardHTML).join("");
    urgentList.innerHTML = criticalOnly.length
        ? criticalOnly.map(buildUrgentCardHTML).join("")
        : '<p style="color: var(--text-muted); font-size: 13.5px;">Sem casos críticos neste momento.</p>';
}

function buildUrgentCardHTML(item) {
    const riskMeta = RISK_LABELS[item.risk] || RISK_LABELS.moderado;
    const statusMeta = STATUS_LABELS[item.status] || STATUS_LABELS.novo;
    const safeId = escapeHtml(item.id);

    return `
        <div class="urgent-item" onclick="openCaseDrawer('${safeId}')">
            <div class="urgent-item-main">
                <div style="display: flex; align-items: center; gap: 8px; margin-bottom: 4px; flex-wrap: wrap;">
                    <span class="case-id-mono">#${safeId}</span>
                    <span class="pill ${riskMeta.cls}">${riskMeta.text} (${escapeHtml(item.riskScore)})</span>
                    <span class="status-badge ${statusMeta.cls}">${statusMeta.text}</span>
                </div>
                <h4>${escapeHtml(item.name)} • ${escapeHtml(item.concelho)}</h4>
                <p>${escapeHtml(item.summary)}</p>
            </div>
            <button class="btn btn-secondary" style="flex-shrink: 0;">Abrir →</button>
        </div>
    `;
}

// Renderizar tabela completa
function renderCasesTable() {
    const tbody = document.getElementById("cases-table-body");
    const query = (document.getElementById("search-input")?.value || "").toLowerCase().trim();
    const statusFilter = document.getElementById("filter-status")?.value || "all";
    const riskFilter = document.getElementById("filter-risk")?.value || "all";

    // TODO: Quando ligares ao Firebase, podes continuar a filtrar aqui ou fazer query direta no Firestore.
    const filtered = casesData.filter(item => {
        const matchesQuery = !query ||
            item.id.toLowerCase().includes(query) ||
            item.name.toLowerCase().includes(query) ||
            item.concelho.toLowerCase().includes(query) ||
            item.summary.toLowerCase().includes(query);

        const matchesStatus = statusFilter === "all" || item.status === statusFilter;
        const matchesRisk = riskFilter === "all" || item.risk === riskFilter;

        return matchesQuery && matchesStatus && matchesRisk;
    });

    if (!filtered.length) {
        tbody.innerHTML = `
            <tr>
                <td colspan="7" style="text-align: center; padding: 34px; color: var(--text-muted);">
                    Nenhum caso encontrado com estes filtros.
                </td>
            </tr>
        `;
        return;
    }

    tbody.innerHTML = filtered.map(item => {
        const riskMeta = RISK_LABELS[item.risk] || RISK_LABELS.moderado;
        const statusMeta = STATUS_LABELS[item.status] || STATUS_LABELS.novo;
        const safeId = escapeHtml(item.id);

        return `
            <tr onclick="openCaseDrawer('${safeId}')">
                <td><span class="case-id-mono">#${safeId}</span></td>
                <td>
                    <div class="case-person-name">${escapeHtml(item.name)}</div>
                    <div class="case-person-meta">${escapeHtml(item.source)}</div>
                </td>
                <td>${escapeHtml(item.concelho)}</td>
                <td><span class="pill ${riskMeta.cls}">${riskMeta.text} • ${escapeHtml(item.riskScore)}</span></td>
                <td><span class="status-badge ${statusMeta.cls}">${statusMeta.text}</span></td>
                <td style="color: var(--text-secondary); font-size: 12.5px;">${escapeHtml(item.date)}</td>
                <td>
                    <button class="btn btn-secondary" style="padding: 6px 12px; font-size: 12px;" onclick="event.stopPropagation(); openCaseDrawer('${safeId}')">
                        Ver Ficha
                    </button>
                </td>
            </tr>
        `;
    }).join("");
}

// Abrir gaveta de detalhe do caso
function openCaseDrawer(caseId) {
    const item = casesData.find(c => c.id === caseId);
    if (!item) return;

    activeCaseId = caseId;
    const riskMeta = RISK_LABELS[item.risk] || RISK_LABELS.moderado;
    const statusMeta = STATUS_LABELS[item.status] || STATUS_LABELS.novo;

    document.getElementById("drawer-case-id").textContent = "#" + item.id;
    document.getElementById("drawer-case-title").textContent = item.name;
    document.getElementById("drawer-badges").innerHTML = `
        <span class="pill ${riskMeta.cls}">Risco ${riskMeta.text} (${escapeHtml(item.riskScore)})</span>
        <span class="status-badge ${statusMeta.cls}">${statusMeta.text}</span>
    `;

    document.getElementById("drawer-concelho").textContent = item.concelho;
    document.getElementById("drawer-contact").textContent = item.contact;
    document.getElementById("drawer-date").textContent = item.date;
    document.getElementById("drawer-source").textContent = item.source;
    document.getElementById("drawer-summary").textContent = item.summary;
    document.getElementById("drawer-status-select").value = item.status;

    document.getElementById("drawer-evidences").innerHTML = item.evidences.map(ev => `
        <div class="evidence-chip">${escapeHtml(ev)}</div>
    `).join("");

    renderDrawerNotes(item);
    document.getElementById("case-drawer-backdrop").classList.add("open");
}

function renderDrawerNotes(item) {
    const list = document.getElementById("drawer-notes-list");
    if (!item.notes.length) {
        list.innerHTML = '<p style="font-size: 12.5px; color: var(--text-muted);">Sem notas internas registadas.</p>';
        return;
    }

    list.innerHTML = item.notes.map(note => `
        <div class="note-box">
            <div>${escapeHtml(note.text)}</div>
            <small>${escapeHtml(note.author)}</small>
        </div>
    `).join("");
}

function closeCaseDrawer() {
    document.getElementById("case-drawer-backdrop").classList.remove("open");
    activeCaseId = null;
}

function closeDrawerOnBackdrop(event) {
    if (event.target.id === "case-drawer-backdrop") {
        closeCaseDrawer();
    }
}

// Guardar estado visualmente (TODO: Ligar a updateDoc no Firebase)
function saveCaseStatus() {
    if (!activeCaseId) return;
    const item = casesData.find(c => c.id === activeCaseId);
    if (!item) return;

    const newStatus = document.getElementById("drawer-status-select").value;
    item.status = newStatus;

    // TODO: Atualizar documento no Firebase aqui

    updateCounters();
    renderPriorityLists();
    renderCasesTable();
    openCaseDrawer(activeCaseId);
    showToast("Estado atualizado visualmente (modo demonstração).");
}

// Adicionar nota visualmente (TODO: Ligar a arrayUnion / subcoleção no Firebase)
function addCaseNote() {
    if (!activeCaseId) return;
    const textarea = document.getElementById("drawer-new-note");
    const text = textarea.value.trim();
    if (!text) return;

    const item = casesData.find(c => c.id === activeCaseId);
    if (!item) return;

    item.notes.unshift({
        text: text,
        author: "Equipa Cubik • Agora mesmo"
    });

    // TODO: Guardar nota na base de dados Firebase aqui

    textarea.value = "";
    renderDrawerNotes(item);
    showToast("Nota adicionada à ficha.");
}

// Modais (Login e Novo Caso)
function openModal(id) {
    const el = document.getElementById(id);
    if (el) el.classList.add("open");
}

function closeModal(id) {
    const el = document.getElementById(id);
    if (el) el.classList.remove("open");
}

function closeModalOnBackdrop(event, id) {
    if (event.target.id === id) {
        closeModal(id);
    }
}

function handleDemoLogin(event) {
    event.preventDefault();
    closeModal("login-modal");
    showToast("Pré-visualização de login concluída.");
}

function handleAddDemoCase(event) {
    event.preventDefault();
    const name = document.getElementById("new-case-name").value.trim();
    const concelho = document.getElementById("new-case-concelho").value;
    const risk = document.getElementById("new-case-risk").value;
    const contact = document.getElementById("new-case-contact").value.trim() || "Não indicado";
    const summary = document.getElementById("new-case-summary").value.trim();

    const nextNum = 42 + casesData.length;
    const newCase = {
        id: "CBK-2026-0" + nextNum,
        name: name,
        concelho: concelho,
        risk: risk,
        riskScore: risk === "critico" ? "80%" : risk === "moderado" ? "45%" : "18%",
        status: "novo",
        date: "Agora mesmo",
        contact: contact,
        source: "Registo Manual (Admin)",
        summary: summary,
        evidences: ["📝 Registo criado manualmente"],
        notes: []
    };

    // TODO: Guardar novo documento no Firebase (addDoc) aqui

    casesData.unshift(newCase);
    event.target.reset();
    closeModal("new-case-modal");
    updateCounters();
    renderPriorityLists();
    renderCasesTable();
    showToast("Novo caso adicionado à pré-visualização.");
}

// Toast visual
let toastTimer = null;
function showToast(msg) {
    const box = document.getElementById("toast-box");
    document.getElementById("toast-message").textContent = msg;
    box.classList.add("show");

    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => {
        box.classList.remove("show");
    }, 3000);
}

// Inicialização da interface
document.addEventListener("DOMContentLoaded", () => {
    updateCounters();
    renderPriorityLists();
    renderCasesTable();
});
