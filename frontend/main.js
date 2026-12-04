// MatchTrip — Navegação mobile acessível + Animação de background controlada por scroll
(() => {
  /* ------------------------------------------------------------------
     1. Menu Mobile
  ------------------------------------------------------------------ */
  const toggleBtn = document.getElementById('mobile-menu-toggle');
  const mobileMenu = document.getElementById('mobile-menu');

  if (toggleBtn && mobileMenu) {
    const setExpanded = (expanded) => {
      toggleBtn.setAttribute('aria-expanded', String(expanded));
      toggleBtn.setAttribute(
        'aria-label',
        expanded ? 'Fechar menu de navegação' : 'Abrir menu de navegação'
      );
      mobileMenu.classList.toggle('hidden', !expanded);
    };

    toggleBtn.addEventListener('click', () => {
      const isExpanded = toggleBtn.getAttribute('aria-expanded') === 'true';
      setExpanded(!isExpanded);
    });

    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && toggleBtn.getAttribute('aria-expanded') === 'true') {
        setExpanded(false);
        toggleBtn.focus();
      }
    });

    mobileMenu.querySelectorAll('a').forEach((link) => {
      link.addEventListener('click', () => setExpanded(false));
    });
  }

  /* ------------------------------------------------------------------
     2. Animação de Background Controlada Exclusivamente pelo Scroll
  ------------------------------------------------------------------ */
  const canvas = document.getElementById('hero-bg-canvas');
  const scrollTrack = document.getElementById('hero-scroll-track');
  if (!canvas || !scrollTrack) return;

  const ctx = canvas.getContext('2d', { alpha: false });
  if (!ctx) return;

  const FRAME_COUNT = 20;
  const FOCAL_X = 0.52;
  const FOCAL_Y = 0.58;
  const DAMPING_SPEED = 11; // Amortecimento suave independente da taxa de atualização (Hz)
  const SETTLE_EPSILON = 0.0002;

  const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  const frames = new Array(FRAME_COUNT);

  let cssWidth = 0;
  let cssHeight = 0;
  let dpr = 1;
  let rafId = null;
  let lastTimestamp = 0;

  const clamp01 = (value) => Math.max(0, Math.min(1, value));

  const getScrollProgress = () => {
    const rect = scrollTrack.getBoundingClientRect();
    const scrollableDistance = scrollTrack.offsetHeight - window.innerHeight;
    if (scrollableDistance <= 0) return 0;
    return clamp01(-rect.top / scrollableDistance);
  };

  let targetProgress = getScrollProgress();
  let currentProgress = targetProgress;

  const getFrameSrc = (index) => {
    const num = String(index + 1).padStart(3, '0');
    return `./imagens_carro/ezgif-frame-${num}.jpg`;
  };

  const getNearestLoadedFrame = (preferredIndex) => {
    if (frames[preferredIndex]) return frames[preferredIndex];
    for (let offset = 1; offset < FRAME_COUNT; offset++) {
      if (preferredIndex - offset >= 0 && frames[preferredIndex - offset]) {
        return frames[preferredIndex - offset];
      }
      if (preferredIndex + offset < FRAME_COUNT && frames[preferredIndex + offset]) {
        return frames[preferredIndex + offset];
      }
    }
    return null;
  };

  const drawImageCover = (img) => {
    if (!img || !img.naturalWidth || !cssWidth || !cssHeight) return;

    const imgRatio = img.naturalWidth / img.naturalHeight;
    const canvasRatio = cssWidth / cssHeight;

    let drawWidth;
    let drawHeight;

    if (canvasRatio > imgRatio) {
      drawWidth = cssWidth;
      drawHeight = cssWidth / imgRatio;
    } else {
      drawHeight = cssHeight;
      drawWidth = cssHeight * imgRatio;
    }

    const offsetX = (cssWidth - drawWidth) * FOCAL_X;
    const offsetY = (cssHeight - drawHeight) * FOCAL_Y;

    ctx.drawImage(img, offsetX, offsetY, drawWidth, drawHeight);
  };

  const renderAtProgress = (progress) => {
    const exactFrame = clamp01(progress) * (FRAME_COUNT - 1);
    const idxA = Math.floor(exactFrame);
    const idxB = Math.min(FRAME_COUNT - 1, idxA + 1);
    const blend = exactFrame - idxA;

    const imgA = getNearestLoadedFrame(idxA);
    if (!imgA) return;

    ctx.globalAlpha = 1;
    drawImageCover(imgA);

    const imgB = frames[idxB];
    if (imgB && idxB !== idxA && blend > 0.001) {
      ctx.globalAlpha = blend;
      drawImageCover(imgB);
      ctx.globalAlpha = 1;
    }
  };

  const resizeCanvas = () => {
    const rect = canvas.getBoundingClientRect();
    if (!rect.width || !rect.height) return;

    dpr = Math.min(window.devicePixelRatio || 1, 2);
    cssWidth = rect.width;
    cssHeight = rect.height;

    const targetW = Math.round(cssWidth * dpr);
    const targetH = Math.round(cssHeight * dpr);

    if (canvas.width !== targetW || canvas.height !== targetH) {
      canvas.width = targetW;
      canvas.height = targetH;
    }

    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.imageSmoothingEnabled = true;
    ctx.imageSmoothingQuality = 'high';

    targetProgress = getScrollProgress();
    if (rafId === null) {
      currentProgress = targetProgress;
    }
    renderAtProgress(currentProgress);
  };

  const stopLoop = () => {
    if (rafId !== null) {
      window.cancelAnimationFrame(rafId);
      rafId = null;
    }
    lastTimestamp = 0;
  };

  const stepAnimation = (timestamp) => {
    if (!lastTimestamp) {
      lastTimestamp = timestamp;
    }

    const dt = Math.min((timestamp - lastTimestamp) / 1000, 0.05);
    lastTimestamp = timestamp;

    const diff = targetProgress - currentProgress;

    if (prefersReducedMotion.matches || Math.abs(diff) <= SETTLE_EPSILON) {
      currentProgress = targetProgress;
      renderAtProgress(currentProgress);
      stopLoop();
      return;
    }

    const factor = 1 - Math.exp(-DAMPING_SPEED * dt);
    currentProgress += diff * factor;
    renderAtProgress(currentProgress);

    rafId = window.requestAnimationFrame(stepAnimation);
  };

  const onScroll = () => {
    targetProgress = getScrollProgress();

    if (prefersReducedMotion.matches) {
      currentProgress = targetProgress;
      renderAtProgress(currentProgress);
      return;
    }

    if (rafId === null && Math.abs(targetProgress - currentProgress) > SETTLE_EPSILON) {
      lastTimestamp = 0;
      rafId = window.requestAnimationFrame(stepAnimation);
    }
  };

  const loadFrame = (index) =>
    new Promise((resolve) => {
      const img = new Image();
      img.decoding = 'async';

      const onLoaded = () => {
        const finish = () => {
          frames[index] = img;
          if (index === 0) {
            resizeCanvas();
            canvas.classList.add('is-ready');
          }
          resolve(true);
        };

        if (typeof img.decode === 'function') {
          img.decode().then(finish).catch(finish);
        } else {
          finish();
        }
      };

      img.onload = onLoaded;
      img.onerror = () => resolve(false);
      img.src = getFrameSrc(index);
    });

  // Listeners passivos de scroll e redimensionamento
  window.addEventListener('scroll', onScroll, { passive: true });

  if (typeof ResizeObserver === 'function') {
    const observer = new ResizeObserver(() => resizeCanvas());
    observer.observe(canvas);
  } else {
    window.addEventListener('resize', resizeCanvas, { passive: true });
  }

  // Pré-carrega todos os 20 frames em paralelo mantendo frame 001 parado no topo
  resizeCanvas();
  Promise.all(Array.from({ length: FRAME_COUNT }, (_, i) => loadFrame(i))).then(() => {
    targetProgress = getScrollProgress();
    if (rafId === null) {
      currentProgress = targetProgress;
    }
    renderAtProgress(currentProgress);
  });
})();

// ======================================================================
// MatchTrip — Ponte Fina de Interface para a API SWI-Prolog (server.py)
// Nenhuma lógica de negócio é executada aqui: apenas I/O e renderização.
// ======================================================================
(() => {
  const SCENARIOS = [
    {
      id: 'norte_abertura',
      tag: 'Norte',
      title: 'Remo obrigatório em Belém',
      subtitle: 'Rodada 1 (Abertura) no Mangueirão • R$ 2.100 • 3 dias',
      params: {
        orcamento: 2100,
        data_inicio: '2026-01-27',
        dias: 3,
        time_favorito: 'remo',
        modo_time: 'obrigatorio',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 4,
      },
    },
    {
      id: 'nordeste_bavi',
      tag: 'Nordeste',
      title: 'Ba-Vi em Salvador',
      subtitle: 'Clássico na Fonte Nova (descarta RJ/SP) • R$ 2.200 • 3 dias',
      params: {
        orcamento: 2200,
        data_inicio: '2026-05-15',
        dias: 3,
        time_favorito: 'bahia',
        modo_time: 'preferencial',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 5,
      },
    },
    {
      id: 'centro_oeste_bsb',
      tag: 'Centro-Oeste',
      title: 'Botafogo obrigatório em Brasília',
      subtitle: 'Clássico no Mané Garrincha • R$ 2.400 • 3 dias',
      params: {
        orcamento: 2400,
        data_inicio: '2026-05-15',
        dias: 3,
        time_favorito: 'botafogo',
        modo_time: 'obrigatorio',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 3,
      },
    },
    {
      id: 'sudeste_final',
      tag: 'Sudeste',
      title: 'Final no Maracanã',
      subtitle: '38ª Rodada Flamengo x Palmeiras • R$ 3.500 • 3 dias',
      params: {
        orcamento: 3500,
        data_inicio: '2026-12-01',
        dias: 3,
        time_favorito: 'flamengo',
        modo_time: 'obrigatorio',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 3,
      },
    },
    {
      id: 'sul_athletiba',
      tag: 'Sul',
      title: 'Athletiba econômico em Curitiba',
      subtitle: 'Rodada 23 na Ligga Arena • R$ 1.800 • 3 dias',
      params: {
        orcamento: 1800,
        data_inicio: '2026-08-21',
        dias: 3,
        time_favorito: 'athletico_pr',
        modo_time: 'preferencial',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 4,
      },
    },
    {
      id: 'bloqueio_rigido',
      tag: 'Bloqueio Rígido',
      title: 'Fla-Flu acima do orçamento',
      subtitle: 'Flamengo obrigatório com R$ 2.000: Prolog bloqueia e explica',
      params: {
        orcamento: 2000,
        data_inicio: '2026-05-15',
        dias: 3,
        time_favorito: 'flamengo',
        modo_time: 'obrigatorio',
        peso_futebol: 5,
        peso_turismo: 4,
        peso_gastronomia: 3,
      },
    },
    {
      id: 'manha_santos',
      tag: 'Turno Manhã',
      title: 'Santos às 11h na Vila Belmiro',
      subtitle: 'Clássico matinal + viagem curta de 2 dias • R$ 1.900',
      params: {
        orcamento: 1900,
        data_inicio: '2026-05-16',
        dias: 2,
        time_favorito: 'santos',
        modo_time: 'obrigatorio',
        peso_futebol: 5,
        peso_turismo: 3,
        peso_gastronomia: 4,
      },
    },
  ];

  const CATEGORY_LABELS = {
    estadio: 'Estádio',
    futebol: 'Futebol',
    turismo: 'Turismo',
    gastronomia: 'Gastronomia',
  };

  const EFFORT_LABELS = {
    baixo: { label: 'Esforço baixo', cls: 'mt-effort-baixo' },
    medio: { label: 'Esforço médio', cls: 'mt-effort-medio' },
    alto: { label: 'Esforço alto', cls: 'mt-effort-alto' },
  };

  const SHIFT_LABELS = {
    manha: 'Manhã',
    tarde: 'Tarde',
    noite: 'Noite',
  };

  // Referências DOM
  const elSwiplDot = document.getElementById('swipl-status-dot');
  const elSwiplText = document.getElementById('swipl-status-text');
  const elCatalogSummary = document.getElementById('catalog-summary');
  const elCatalogMatchesBody = document.getElementById('catalog-matches-body');
  const elScenariosGrid = document.getElementById('scenarios-grid');
  const elActiveScenarioBadge = document.getElementById('active-scenario-badge');

  const elPlanForm = document.getElementById('plan-form');
  const elOrcamento = document.getElementById('input-orcamento');
  const elData = document.getElementById('input-data');
  const elDias = document.getElementById('input-dias');
  const elLabelDias = document.getElementById('label-dias');
  const elTime = document.getElementById('input-time');
  const elPesoFut = document.getElementById('input-peso-futebol');
  const elPesoTur = document.getElementById('input-peso-turismo');
  const elPesoGas = document.getElementById('input-peso-gastronomia');
  const elLabelFut = document.getElementById('label-peso-futebol');
  const elLabelTur = document.getElementById('label-peso-turismo');
  const elLabelGas = document.getElementById('label-peso-gastronomia');
  const elFormFeedback = document.getElementById('form-feedback');
  const elBtnSubmit = document.getElementById('btn-submit-plan');
  const elBtnSubmitLabel = document.getElementById('btn-submit-label');

  const elDiagnostics = document.getElementById('search-diagnostics');
  const elEngineError = document.getElementById('engine-error-box');
  const elTopDest = document.getElementById('top-destination-container');
  const elRankingSection = document.getElementById('ranking-section');
  const elRankingBody = document.getElementById('ranking-table-body');
  const elItinerarySection = document.getElementById('itinerary-section');
  const elItineraryHeading = document.getElementById('itinerary-heading');
  const elItinerarySelect = document.getElementById('itinerary-city-select');
  const elAuditBadges = document.getElementById('audit-badges');
  const elTripBar = document.getElementById('itinerary-trip-bar');
  const elTimeline = document.getElementById('itinerary-timeline');

  const elJustificativas = document.getElementById('justificativas-list');
  const elRebaixados = document.getElementById('rebaixados-list');
  const elDescartadosCount = document.getElementById('descartados-count');
  const elDescartadosGrid = document.getElementById('descartados-grid');
  const elCmdPreview = document.getElementById('prolog-command-preview');
  const elGoalPreview = document.getElementById('prolog-goal-preview');
  const elBtnCopyCmd = document.getElementById('btn-copy-command');

  if (!elPlanForm) return;

  // Estado puramente de visualização da última resposta do SWI-Prolog
  const state = {
    activeScenarioId: null,
    lastPayload: null,
    lastPlanResponse: null,
    itineraryCache: new Map(),
  };

  const escapeHtml = (value) =>
    String(value ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');

  const formatBRL = (value) => {
    const num = Number(value) || 0;
    return `R$ ${Math.round(num).toLocaleString('pt-BR')}`;
  };

  const formatCodeLabel = (code) =>
    String(code || '')
      .replace(/_/g, ' ')
      .replace(/^\w/, (c) => c.toUpperCase());

  const formatRegionSlug = (slug) =>
    String(slug || '')
      .replace(/_/g, ' ')
      .replace(/\b\w/g, (c) => c.toUpperCase());

  const getSelectedTeamMode = () => {
    const checked = elPlanForm.querySelector('input[name="modo_time"]:checked');
    return checked ? checked.value : 'preferencial';
  };

  const setSelectedTeamMode = (mode) => {
    const radio = elPlanForm.querySelector(`input[name="modo_time"][value="${mode}"]`);
    if (radio) radio.checked = true;
  };

  const updateSliderLabels = () => {
    elLabelDias.textContent = `${elDias.value} dias`;
    elLabelFut.textContent = `${elPesoFut.value} / 5`;
    elLabelTur.textContent = `${elPesoTur.value} / 5`;
    elLabelGas.textContent = `${elPesoGas.value} / 5`;
  };

  const readFormPayload = () => ({
    orcamento: Number.parseInt(elOrcamento.value, 10),
    data_inicio: elData.value,
    dias: Number.parseInt(elDias.value, 10),
    time_favorito: elTime.value || 'nenhum',
    modo_time: getSelectedTeamMode(),
    peso_futebol: Number.parseInt(elPesoFut.value, 10),
    peso_turismo: Number.parseInt(elPesoTur.value, 10),
    peso_gastronomia: Number.parseInt(elPesoGas.value, 10),
  });

  const applyParamsToForm = (params) => {
    elOrcamento.value = String(params.orcamento);
    elData.value = params.data_inicio;
    elDias.value = String(params.dias);
    if (elTime.querySelector(`option[value="${params.time_favorito}"]`)) {
      elTime.value = params.time_favorito;
    } else {
      elTime.dataset.pendingValue = params.time_favorito;
    }
    setSelectedTeamMode(params.modo_time);
    elPesoFut.value = String(params.peso_futebol);
    elPesoTur.value = String(params.peso_turismo);
    elPesoGas.value = String(params.peso_gastronomia);
    updateSliderLabels();
  };

  const setLoading = (isLoading, message) => {
    elBtnSubmit.disabled = isLoading;
    elBtnSubmitLabel.textContent = isLoading
      ? 'Consultando SWI-Prolog...'
      : 'Planejar viagem com SWI-Prolog';
    if (message) {
      elFormFeedback.textContent = message;
    }
  };

  /* ------------------------------------------------------------------
     1. Status do Motor SWI-Prolog (GET /api/status)
  ------------------------------------------------------------------ */
  const loadStatus = async () => {
    try {
      const res = await fetch('/api/status');
      const data = await res.json();
      if (data.available) {
        elSwiplDot.className = 'h-2 w-2 rounded-full bg-pitch';
        elSwiplText.textContent = data.version || 'SWI-Prolog ativo';
      } else {
        elSwiplDot.className = 'h-2 w-2 rounded-full bg-red-600';
        elSwiplText.textContent = data.version || 'SWI-Prolog indisponível';
      }
    } catch {
      elSwiplDot.className = 'h-2 w-2 rounded-full bg-red-600';
      elSwiplText.textContent = 'Erro ao contatar /api/status';
    }
  };

  /* ------------------------------------------------------------------
     2. Catálogo da Série A 2026 (GET /api/catalog)
  ------------------------------------------------------------------ */
  const loadCatalog = async () => {
    try {
      const res = await fetch('/api/catalog');
      const data = await res.json();
      const cidades = data.cidades || [];
      const clubes = data.clubes || [];
      const partidas = data.partidas || [];

      elCatalogSummary.textContent =
        `Base carregada (${data.via_prolog ? 'via SWI-Prolog' : 'leitura estática'}): ` +
        `${cidades.length} cidades • ${clubes.length} clubes • ${partidas.length} partidas Série A 2026`;

      const currentSelection = elTime.dataset.pendingValue || elTime.value || 'nenhum';
      const sortedClubs = [...clubes].sort((a, b) => a.nome.localeCompare(b.nome, 'pt-BR'));
      elTime.innerHTML =
        '<option value="nenhum">Nenhum (neutro / foco no melhor evento)</option>' +
        sortedClubs
          .map((cl) => {
            const suffix = cl.regiao_nome ? ` — ${cl.regiao_nome}` : '';
            return `<option value="${escapeHtml(cl.id)}">${escapeHtml(cl.nome)} (${escapeHtml(cl.cidade_nome)}${escapeHtml(suffix)})</option>`;
          })
          .join('');

      if (elTime.querySelector(`option[value="${currentSelection}"]`)) {
        elTime.value = currentSelection;
      }
      delete elTime.dataset.pendingValue;

      const sortedMatches = [...partidas].sort((a, b) =>
        `${a.data_iso} ${a.horario}`.localeCompare(`${b.data_iso} ${b.horario}`)
      );

      elCatalogMatchesBody.innerHTML = sortedMatches
        .map(
          (p) => `
          <tr class="hover:bg-surface/60">
            <td class="py-2 pr-4 font-mono text-ink font-medium">R${escapeHtml(p.rodada)}</td>
            <td class="py-2 pr-4 font-mono">${escapeHtml(p.data)}</td>
            <td class="py-2 pr-4 font-mono">${escapeHtml(p.horario)}</td>
            <td class="py-2 pr-4">${escapeHtml(p.regiao_nome || '')}</td>
            <td class="py-2 pr-4">${escapeHtml(p.cidade_nome)} (${escapeHtml(p.uf)})</td>
            <td class="py-2 pr-4 font-semibold text-ink">${escapeHtml(p.mandante)} x ${escapeHtml(p.visitante)}</td>
            <td class="py-2 pr-4">${escapeHtml(p.estadio)}</td>
            <td class="py-2 pr-4">${escapeHtml(p.tipo_jogo_rotulo)}</td>
            <td class="py-2 pr-4 font-mono">${escapeHtml(formatBRL(p.custo_ingresso_base))}</td>
            <td class="py-2 pr-4 font-mono">${escapeHtml(formatBRL(p.acrescimo_total || 0))}</td>
            <td class="py-2 font-mono font-semibold text-pitch">${escapeHtml(formatBRL(p.custo_ingresso))}</td>
          </tr>`
        )
        .join('');
    } catch {
      elCatalogSummary.textContent = 'Falha ao carregar catálogo em /api/catalog.';
    }
  };

  /* ------------------------------------------------------------------
     3. Renderização dos 7 Cenários Rápidos
  ------------------------------------------------------------------ */
  const renderScenarioButtons = () => {
    elScenariosGrid.innerHTML = SCENARIOS.map((sc) => {
      const isActive = state.activeScenarioId === sc.id;
      const isBlock = sc.id === 'bloqueio_rigido';
      const tagClass = isBlock
        ? 'bg-amberline-soft text-amberline border-amberline/30'
        : 'bg-pitch-soft text-pitch border-pitch/20';

      return `
        <button
          type="button"
          data-scenario-id="${escapeHtml(sc.id)}"
          class="mt-scenario-btn ${isActive ? 'is-active' : ''} rounded-2xl border border-ink/10 bg-white/80 p-4 flex flex-col justify-between gap-2 focus:outline-none focus-visible:ring-2 focus-visible:ring-pitch/40"
        >
          <span class="inline-flex self-start items-center rounded-full border ${tagClass} px-2.5 py-0.5 font-mono text-[10.5px] font-medium uppercase tracking-[0.05em]">
            ${escapeHtml(sc.tag)}
          </span>
          <span class="block text-[14px] font-semibold text-ink leading-snug">
            ${escapeHtml(sc.title)}
          </span>
          <span class="block text-[12px] text-ink-subtle leading-relaxed">
            ${escapeHtml(sc.subtitle)}
          </span>
        </button>`;
    }).join('');

    elScenariosGrid.querySelectorAll('[data-scenario-id]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const scenario = SCENARIOS.find((item) => item.id === btn.dataset.scenarioId);
        if (!scenario) return;
        state.activeScenarioId = scenario.id;
        applyParamsToForm(scenario.params);
        renderScenarioButtons();
        elActiveScenarioBadge.textContent = `Cenário ativo: ${scenario.tag} — ${scenario.title}`;
        elActiveScenarioBadge.classList.remove('hidden');
        runPlan(scenario.params, true);
      });
    });
  };

  /* ------------------------------------------------------------------
     4. Renderização das Respostas do Motor SWI-Prolog
  ------------------------------------------------------------------ */
  const updatePrologAuditBox = (commandPreview, prologGoal) => {
    elCmdPreview.textContent = commandPreview || 'Nenhuma consulta executada.';
    elGoalPreview.textContent = prologGoal || 'Nenhum objetivo avaliado.';
  };

  const renderSearchDiagnostics = (diags, hasRanking) => {
    if (!diags || diags.length === 0) {
      elDiagnostics.innerHTML = '';
      elDiagnostics.classList.add('hidden');
      return;
    }

    elDiagnostics.classList.remove('hidden');
    elDiagnostics.innerHTML = diags
      .map((item) => {
        const boxCls = hasRanking
          ? 'border-pitch/25 bg-pitch-soft/75 text-ink'
          : 'border-amberline/45 bg-amberline-soft/90 text-ink';
        const tagCls = hasRanking ? 'text-pitch' : 'text-[#8F6015]';

        return `
          <div class="rounded-2xl border ${boxCls} px-5 py-4">
            <p class="font-mono text-[11px] uppercase tracking-[0.06em] font-semibold ${tagCls}">
              ${escapeHtml(formatCodeLabel(item.codigo))}
            </p>
            <p class="mt-1 text-[14px] leading-relaxed text-ink">
              ${escapeHtml(item.texto)}
            </p>
          </div>`;
      })
      .join('');
  };

  const renderTopDestination = (top, payload) => {
    const match = top.partida;
    const turnoLabel = SHIFT_LABELS[match.turno_jogo] || match.turno_jogo || '';
    const acresc = Number(match.acrescimo_total || 0);
    const folga = payload.orcamento - top.custo_estimado;
    const acrescTxt =
      acresc > 0
        ? `Inclui acréscimo dinâmico de ${formatBRL(acresc)}`
        : 'Sem acréscimo dinâmico de evento';

    elTopDest.innerHTML = `
      <div class="rounded-3xl border-2 border-pitch bg-pitch-soft/55 p-6 sm:p-8 shadow-editorial">
        <div class="flex flex-col lg:flex-row lg:items-start justify-between gap-6">
          <div class="max-w-3xl">
            <div class="flex flex-wrap items-center gap-2 mb-3">
              <span class="inline-flex items-center rounded-full bg-pitch px-3 py-1 font-mono text-[11px] font-medium uppercase tracking-[0.06em] text-white">
                #${escapeHtml(top.posicao)} Recomendação SWI-Prolog
              </span>
              <span class="inline-flex items-center rounded-full border border-pitch/25 bg-white px-3 py-1 font-mono text-[11px] text-pitch">
                ${escapeHtml(top.regiao_nome || '')}
              </span>
              <span class="inline-flex items-center rounded-full border border-amberline/35 bg-amberline-soft px-3 py-1 font-mono text-[11px] text-[#8F6015]">
                Rodada ${escapeHtml(match.rodada)} • ${escapeHtml(match.tipo_jogo_rotulo)}
              </span>
            </div>

            <h3 class="font-display text-2xl sm:text-3xl font-medium tracking-[-0.02em] text-ink">
              ${escapeHtml(top.cidade_nome)} (${escapeHtml(top.uf)}) — ${escapeHtml(match.mandante)} x ${escapeHtml(match.visitante)}
            </h3>

            <p class="mt-2 text-[14.5px] leading-relaxed text-ink-muted">
              ${escapeHtml(top.perfil)}
            </p>

            <p class="mt-3 text-[13.5px] text-ink">
              <strong>Estádio &amp; Turno:</strong> ${escapeHtml(match.estadio)} •
              ${escapeHtml(match.data)} às ${escapeHtml(match.horario)} (${escapeHtml(turnoLabel)}) •
              Dia ${escapeHtml(top.dia_jogo)} de ${escapeHtml(payload.dias)}
            </p>
            <p class="mt-1 text-[13px] text-ink-subtle">
              Ingresso final: <strong class="text-ink">${escapeHtml(formatBRL(match.custo_ingresso))}</strong>
              (base ${escapeHtml(formatBRL(match.custo_ingresso_base))}) • ${escapeHtml(acrescTxt)}
            </p>
          </div>

          <div class="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-2 gap-3 shrink-0 lg:min-w-[300px]">
            <div class="rounded-2xl border border-ink/10 bg-white px-4 py-3">
              <p class="font-mono text-[10.5px] uppercase tracking-[0.05em] text-ink-subtle">Score Prolog</p>
              <p class="mt-1 font-display text-2xl font-semibold text-pitch">${escapeHtml(top.score)} pts</p>
            </div>
            <div class="rounded-2xl border border-ink/10 bg-white px-4 py-3">
              <p class="font-mono text-[10.5px] uppercase tracking-[0.05em] text-ink-subtle">Custo Total</p>
              <p class="mt-1 font-display text-2xl font-semibold text-ink">${escapeHtml(formatBRL(top.custo_estimado))}</p>
            </div>
            <div class="rounded-2xl border border-ink/10 bg-white px-4 py-3">
              <p class="font-mono text-[10.5px] uppercase tracking-[0.05em] text-ink-subtle">Folga Orç.</p>
              <p class="mt-1 font-mono text-[15px] font-semibold text-pitch">${escapeHtml(formatBRL(folga))}</p>
            </div>
            <div class="rounded-2xl border border-ink/10 bg-white px-4 py-3">
              <p class="font-mono text-[10.5px] uppercase tracking-[0.05em] text-ink-subtle">Acrésc. Evento</p>
              <p class="mt-1 font-mono text-[15px] font-semibold text-amberline">${escapeHtml(formatBRL(acresc))}</p>
            </div>
          </div>
        </div>
      </div>`;
  };

  const renderRankingTable = (ranking) => {
    elRankingSection.classList.remove('hidden');
    elRankingBody.innerHTML = ranking
      .map((item) => {
        const p = item.partida;
        const d = item.detalhes_score;
        const isLeader = item.posicao === 1;
        return `
          <tr class="${isLeader ? 'bg-pitch-soft/50 font-medium text-ink' : 'hover:bg-surface/60'}">
            <td class="py-2.5 pr-4 font-mono font-semibold text-pitch">#${escapeHtml(item.posicao)}</td>
            <td class="py-2.5 pr-4">${escapeHtml(item.regiao_nome || '')}</td>
            <td class="py-2.5 pr-4 font-semibold text-ink">${escapeHtml(item.cidade_nome)} (${escapeHtml(item.uf)})</td>
            <td class="py-2.5 pr-4 font-mono">R${escapeHtml(p.rodada)}</td>
            <td class="py-2.5 pr-4">${escapeHtml(p.mandante)} x ${escapeHtml(p.visitante)}</td>
            <td class="py-2.5 pr-4">${escapeHtml(p.tipo_jogo_rotulo)}</td>
            <td class="py-2.5 pr-4 font-mono">${escapeHtml(p.data)} ${escapeHtml(p.horario)}</td>
            <td class="py-2.5 pr-4">${escapeHtml(p.estadio)}</td>
            <td class="py-2.5 pr-4 font-mono">${escapeHtml(formatBRL(p.acrescimo_total || 0))}</td>
            <td class="py-2.5 pr-4 font-mono font-semibold text-ink">${escapeHtml(formatBRL(item.custo_estimado))}</td>
            <td class="py-2.5 pr-4 font-mono font-semibold text-pitch">${escapeHtml(item.score)}</td>
            <td class="py-2.5 pr-3 font-mono">${escapeHtml(d.time_favorito)}</td>
            <td class="py-2.5 pr-3 font-mono">${escapeHtml(d.importancia_partida)}</td>
            <td class="py-2.5 pr-3 font-mono">${escapeHtml(d.futebol_estadio)}</td>
            <td class="py-2.5 pr-3 font-mono">${escapeHtml(d.turismo)}</td>
            <td class="py-2.5 pr-3 font-mono">${escapeHtml(d.gastronomia)}</td>
            <td class="py-2.5 font-mono">${escapeHtml(d.economia)}</td>
          </tr>`;
      })
      .join('');
  };

  const renderAuditBadges = (esforcoOk, diasOk, semDupOk) => {
    const items = [
      {
        ok: Boolean(esforcoOk),
        pred: 'roteiro_respeita_esforco/2',
        title: 'Sem esforço alto antes do jogo',
      },
      {
        ok: Boolean(diasOk),
        pred: 'roteiro_cobre_dias/2',
        title: 'Todos os dias preenchidos sem lacunas',
      },
      {
        ok: Boolean(semDupOk),
        pred: 'roteiro_sem_duplicacoes/1',
        title: 'Zero atrações duplicadas no roteiro',
      },
    ];

    elAuditBadges.innerHTML = items
      .map((item) => {
        const cls = item.ok
          ? 'border-pitch/25 bg-pitch-soft/75 text-ink'
          : 'border-amberline/50 bg-amberline-soft text-ink';
        const dotCls = item.ok ? 'bg-pitch' : 'bg-amberline';
        const statusTxt = item.ok ? 'APROVADO' : 'ALERTA';

        return `
          <div class="rounded-2xl border ${cls} px-4 py-3 flex items-start gap-3">
            <span class="mt-1.5 h-2 w-2 rounded-full ${dotCls} shrink-0"></span>
            <div class="min-w-0">
              <div class="flex items-center gap-2 flex-wrap">
                <code class="font-mono text-[11.5px] font-medium text-ink">${escapeHtml(item.pred)}</code>
                <span class="font-mono text-[10px] font-semibold uppercase tracking-[0.06em] text-pitch">
                  ${statusTxt}
                </span>
              </div>
              <p class="mt-0.5 text-[12.5px] text-ink-muted">${escapeHtml(item.title)}</p>
            </div>
          </div>`;
      })
      .join('');
  };

  const renderItineraryDetails = (option, payload, itineraryData) => {
    const match = option.partida;
    const turnoLabel = SHIFT_LABELS[match.turno_jogo] || match.turno_jogo || '';
    const roteiro = itineraryData.roteiro || [];

    elItineraryHeading.textContent = `Roteiro de ${payload.dias} dias — ${option.cidade_nome} (${option.uf})`;

    renderAuditBadges(
      itineraryData.regra_esforco_pre_jogo_ok,
      itineraryData.roteiro_dias_completos_ok,
      itineraryData.roteiro_sem_duplicacoes_ok
    );

    elTripBar.innerHTML = `
      <div>
        <p class="font-mono text-[10.5px] uppercase tracking-[0.06em] text-ink-subtle">Destino</p>
        <p class="mt-0.5 text-[14px] font-semibold text-ink">${escapeHtml(option.cidade_nome)} (${escapeHtml(option.uf)})</p>
        <p class="text-[12px] text-ink-subtle">${escapeHtml(option.regiao_nome || '')} • ${escapeHtml(payload.dias)} dias</p>
      </div>
      <div>
        <p class="font-mono text-[10.5px] uppercase tracking-[0.06em] text-ink-subtle">Partida Principal</p>
        <p class="mt-0.5 text-[14px] font-semibold text-ink">${escapeHtml(match.mandante)} x ${escapeHtml(match.visitante)}</p>
        <p class="text-[12px] text-ink-subtle">Rodada ${escapeHtml(match.rodada)} • ${escapeHtml(match.tipo_jogo_rotulo)}</p>
      </div>
      <div>
        <p class="font-mono text-[10.5px] uppercase tracking-[0.06em] text-ink-subtle">Estádio &amp; Turno</p>
        <p class="mt-0.5 text-[14px] font-semibold text-ink">${escapeHtml(match.estadio)}</p>
        <p class="text-[12px] text-ink-subtle">Dia ${escapeHtml(option.dia_jogo)} • ${escapeHtml(match.data)} ${escapeHtml(match.horario)} (${escapeHtml(turnoLabel)})</p>
      </div>
      <div>
        <p class="font-mono text-[10.5px] uppercase tracking-[0.06em] text-ink-subtle">Custo Estimado</p>
        <p class="mt-0.5 font-mono text-[15px] font-semibold text-pitch">${escapeHtml(formatBRL(option.custo_estimado))}</p>
        <p class="text-[12px] text-ink-subtle">Ingresso final: ${escapeHtml(formatBRL(match.custo_ingresso))}</p>
      </div>`;

    elTimeline.innerHTML = roteiro
      .map((diaInfo) => {
        const diaNum = Number(diaInfo.dia);
        const isMatchDay = diaNum === Number(option.dia_jogo);
        const atividades = diaInfo.atividades || [];

        const cardsHtml = atividades
          .map((ativ) => {
            const isMatch = ativ.tipo === 'jogo';
            const cardCls = isMatch
              ? 'border-2 border-pitch bg-pitch-soft/60'
              : 'border border-ink/10 bg-canvas/70';
            const catLabel = CATEGORY_LABELS[ativ.categoria] || ativ.categoria;
            const eff = EFFORT_LABELS[ativ.esforco] || {
              label: ativ.esforco,
              cls: 'bg-surface text-ink-muted border border-ink/10',
            };

            return `
              <article class="rounded-2xl ${cardCls} px-5 py-4">
                <div class="flex flex-wrap items-center justify-between gap-2">
                  <span class="font-mono text-[11px] font-semibold uppercase tracking-[0.06em] text-pitch">
                    ${escapeHtml(ativ.turno)}
                  </span>
                  <div class="flex flex-wrap items-center gap-1.5">
                    ${
                      isMatch
                        ? '<span class="rounded-full bg-pitch px-2.5 py-0.5 font-mono text-[10.5px] font-medium text-white">Evento Principal</span>'
                        : ''
                    }
                    <span class="rounded-full border border-ink/10 bg-white px-2.5 py-0.5 text-[11.5px] font-medium text-ink-muted">
                      ${escapeHtml(catLabel)}
                    </span>
                    <span class="rounded-full px-2.5 py-0.5 text-[11.5px] font-medium ${eff.cls}">
                      ${escapeHtml(eff.label)}
                    </span>
                    <span class="rounded-full border border-ink/10 bg-white px-2.5 py-0.5 text-[11.5px] text-ink-subtle">
                      Região: ${escapeHtml(formatRegionSlug(ativ.regiao))}
                    </span>
                  </div>
                </div>
                <h4 class="mt-1.5 text-[15.5px] font-semibold text-ink leading-snug">
                  ${escapeHtml(ativ.nome)}
                </h4>
              </article>`;
          })
          .join('');

        return `
          <div class="mt-tl-day">
            <div class="mt-tl-rail">
              <div class="mt-tl-marker ${isMatchDay ? 'mt-tl-marker-match' : ''}">${escapeHtml(diaNum)}</div>
              <div class="mt-tl-line"></div>
            </div>
            <div class="mt-tl-body">
              <div class="flex flex-wrap items-center gap-2.5 mb-3 pt-1">
                <span class="font-display text-lg font-semibold text-ink">Dia ${escapeHtml(diaNum)}</span>
                <span class="text-[13.5px] font-medium text-ink-muted">— ${escapeHtml(diaInfo.papel)}</span>
                ${
                  isMatchDay
                    ? '<span class="rounded-full bg-pitch px-2.5 py-0.5 font-mono text-[10.5px] font-medium text-white">Dia da Partida</span>'
                    : ''
                }
              </div>
              <div class="space-y-3">${cardsHtml}</div>
            </div>
          </div>`;
      })
      .join('');
  };

  const renderTransparencyBlock = (data) => {
    const ranking = data.ranking || [];
    const justificativas = data.justificativas || [];
    const rebaixados = data.rebaixados || [];
    const descartados = data.descartados || [];

    // Justificativas do #1
    if (ranking.length > 0 && justificativas.length > 0) {
      elJustificativas.innerHTML = justificativas
        .map(
          (item) => `
          <div class="rounded-2xl border border-ink/[0.08] bg-canvas/80 px-4 py-3">
            <p class="font-mono text-[11px] font-medium uppercase tracking-[0.05em] text-pitch">
              ${escapeHtml(formatCodeLabel(item.codigo))}
            </p>
            <p class="mt-1 text-[13.5px] text-ink leading-relaxed">${escapeHtml(item.texto)}</p>
          </div>`
        )
        .join('');
    } else {
      elJustificativas.innerHTML =
        '<p class="text-[14px] text-ink-subtle">Nenhum destino cumpriu todas as restrições rígidas nesta consulta. Consulte o diagnóstico acima e os descartes abaixo.</p>';
    }

    // Rebaixados (#2+)
    if (rebaixados.length > 0) {
      elRebaixados.innerHTML = rebaixados
        .map((reb) => {
          const motivosHtml = (reb.motivos || [])
            .map((m) => `<li class="text-[13px] text-ink-muted">${escapeHtml(m.texto)}</li>`)
            .join('');
          return `
            <div class="rounded-2xl border border-ink/[0.08] bg-canvas/80 px-4 py-3.5">
              <div class="flex flex-wrap items-center justify-between gap-2">
                <span class="text-[14px] font-semibold text-ink">
                  ${escapeHtml(reb.cidade_nome)} (${escapeHtml(reb.uf)})
                  ${reb.regiao_nome ? `<span class="font-normal text-ink-subtle">• ${escapeHtml(reb.regiao_nome)}</span>` : ''}
                </span>
                <span class="font-mono text-[12px] text-amberline font-medium">
                  ${escapeHtml(reb.score)} pts (-${escapeHtml(reb.diferenca_lider)} pts)
                </span>
              </div>
              <ul class="mt-2 list-disc pl-5 space-y-1">${motivosHtml}</ul>
            </div>`;
        })
        .join('');
    } else if (ranking.length === 1) {
      elRebaixados.innerHTML =
        '<p class="text-[14px] text-ink-subtle">Apenas um destino satisfez todas as restrições rígidas ativas; não houve concorrentes viáveis rebaixados.</p>';
    } else {
      elRebaixados.innerHTML =
        '<p class="text-[14px] text-ink-subtle">Sem destinos viáveis para comparação de ranking.</p>';
    }

    // Descartados
    elDescartadosCount.textContent = `${descartados.length} cidade(s) descartada(s)`;
    if (descartados.length > 0) {
      elDescartadosGrid.innerHTML = descartados
        .map((desc) => {
          const motivosHtml = (desc.motivos || [])
            .map(
              (m) => `
              <li class="text-[13px] text-ink-muted leading-relaxed">
                <strong class="text-ink">${escapeHtml(formatCodeLabel(m.codigo))}:</strong>
                ${escapeHtml(m.texto)}
              </li>`
            )
            .join('');

          return `
            <article class="rounded-2xl border border-ink/10 bg-canvas/75 px-5 py-4">
              <div class="flex flex-wrap items-center justify-between gap-2">
                <h4 class="text-[15px] font-semibold text-ink">
                  ${escapeHtml(desc.cidade_nome)} (${escapeHtml(desc.uf)})
                </h4>
                <div class="flex flex-wrap items-center gap-1.5">
                  ${
                    desc.regiao_nome
                      ? `<span class="rounded-full border border-ink/10 bg-white px-2.5 py-0.5 font-mono text-[10.5px] text-ink-subtle">${escapeHtml(desc.regiao_nome)}</span>`
                      : ''
                  }
                  <span class="rounded-full border border-ink/10 bg-white px-2.5 py-0.5 font-mono text-[10.5px] text-ink-muted">
                    Ref. ${escapeHtml(formatBRL(desc.custo_referencia))}
                  </span>
                  <span class="rounded-full border border-ink/10 bg-white px-2.5 py-0.5 font-mono text-[10.5px] text-ink-muted">
                    Mín. ${escapeHtml(desc.duracao_minima)} dias
                  </span>
                </div>
              </div>
              <ul class="mt-2.5 list-disc pl-5 space-y-1.5">${motivosHtml}</ul>
            </article>`;
        })
        .join('');
    } else {
      elDescartadosGrid.innerHTML =
        '<p class="col-span-full text-[14px] text-pitch font-medium">Nenhuma cidade foi descartada: todas atenderam orçamento, duração, janela de datas e filtro de time favorito.</p>';
    }
  };

  /* ------------------------------------------------------------------
     5. Chamadas HTTP ao FastAPI (/api/plan e /api/itinerary)
  ------------------------------------------------------------------ */
  const handleSelectItineraryCity = async (cidadeId) => {
    const planResp = state.lastPlanResponse;
    const payload = state.lastPayload;
    if (!planResp || !planResp.data || !payload) return;

    const ranking = planResp.data.ranking || [];
    const chosen = ranking.find((item) => item.cidade_id === cidadeId);
    if (!chosen) return;

    // Se for o líder (#1), já veio pronto em /api/plan
    if (chosen.cidade_id === ranking[0].cidade_id) {
      renderItineraryDetails(chosen, payload, planResp.data);
      updatePrologAuditBox(planResp.command_preview, planResp.prolog_goal);
      return;
    }

    // Caso contrário, consulta POST /api/itinerary (com cache para a mesma busca)
    const cached = state.itineraryCache.get(cidadeId);
    if (cached) {
      renderItineraryDetails(chosen, payload, cached.data);
      updatePrologAuditBox(cached.command_preview, cached.prolog_goal);
      return;
    }

    elTimeline.innerHTML =
      '<p class="font-mono text-[13px] text-ink-subtle py-4">Consultando POST /api/itinerary no SWI-Prolog...</p>';

    try {
      const res = await fetch('/api/itinerary', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          cidade_id: chosen.cidade_id,
          partida_id: chosen.partida.id,
          dia_jogo: chosen.dia_jogo,
          dias: payload.dias,
          time_favorito: payload.time_favorito,
          modo_time: payload.modo_time,
          peso_futebol: payload.peso_futebol,
          peso_turismo: payload.peso_turismo,
          peso_gastronomia: payload.peso_gastronomia,
        }),
      });
      const itResp = await res.json();
      if (!itResp.ok || !itResp.data) {
        elTimeline.innerHTML = `<p class="text-[14px] text-red-700">${escapeHtml(itResp.error || 'Falha ao consultar roteiro no SWI-Prolog.')}</p>`;
        return;
      }
      state.itineraryCache.set(cidadeId, itResp);
      renderItineraryDetails(chosen, payload, itResp.data);
      updatePrologAuditBox(itResp.command_preview, itResp.prolog_goal);
    } catch {
      elTimeline.innerHTML =
        '<p class="text-[14px] text-red-700">Erro de rede ao consultar POST /api/itinerary.</p>';
    }
  };

  const runPlan = async (payload, scrollToResults = false) => {
    state.lastPayload = payload;
    state.itineraryCache.clear();
    elEngineError.classList.add('hidden');
    setLoading(true, 'Executando regras declarativas em prolog/rules_planner.pl...');

    try {
      const res = await fetch('/api/plan', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const resp = await res.json();
      state.lastPlanResponse = resp;
      updatePrologAuditBox(resp.command_preview, resp.prolog_goal);

      if (!resp.ok || !resp.data) {
        elEngineError.textContent = resp.error || 'Erro ao consultar o motor SWI-Prolog.';
        elEngineError.classList.remove('hidden');
        elTopDest.innerHTML = '';
        elRankingSection.classList.add('hidden');
        elItinerarySection.classList.add('hidden');
        setLoading(false, 'Falha na consulta ao motor SWI-Prolog.');
        return;
      }

      const data = resp.data;
      const ranking = data.ranking || [];
      renderSearchDiagnostics(data.diagnostico_busca, ranking.length > 0);
      renderTransparencyBlock(data);

      if (ranking.length > 0) {
        const top = ranking[0];
        renderTopDestination(top, payload);
        renderRankingTable(ranking);

        elItinerarySection.classList.remove('hidden');
        elItinerarySelect.innerHTML = ranking
          .map(
            (item) =>
              `<option value="${escapeHtml(item.cidade_id)}">#${escapeHtml(item.posicao)} ${escapeHtml(item.cidade_nome)} (${escapeHtml(item.uf)}) — ${escapeHtml(item.partida.mandante)} x ${escapeHtml(item.partida.visitante)} (R${escapeHtml(item.partida.rodada)})</option>`
          )
          .join('');
        elItinerarySelect.value = top.cidade_id;
        renderItineraryDetails(top, payload, data);

        setLoading(
          false,
          `Inferência concluída: ${top.cidade_nome} (${top.uf}) lidera com ${top.score} pts (${ranking.length} destino(s) viável(is)).`
        );
      } else {
        elTopDest.innerHTML = `
          <div class="rounded-3xl border border-amberline/45 bg-amberline-soft/75 p-6 sm:p-7">
            <p class="font-mono text-[11px] uppercase tracking-[0.06em] text-[#8F6015] font-semibold">
              Restrição rígida sem solução viável
            </p>
            <h3 class="mt-1 font-display text-2xl font-medium text-ink">
              Nenhum destino satisfez simultaneamente todos os filtros ativos
            </h3>
            <p class="mt-2 text-[14px] text-ink-muted">
              O motor SWI-Prolog preservou sua restrição rígida sem substituições silenciosas.
              Veja o diagnóstico acima e os motivos exatos de descarte por cidade na seção abaixo.
            </p>
          </div>`;
        elRankingSection.classList.add('hidden');
        elItinerarySection.classList.add('hidden');
        setLoading(false, 'Consulta concluída: nenhum destino satisfez todas as restrições rígidas.');
      }

      if (scrollToResults) {
        const target = document.getElementById('roteiro-auditoria');
        if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    } catch {
      elEngineError.textContent =
        'Não foi possível conectar ao servidor FastAPI (/api/plan). Verifique se `uvicorn server:app` está em execução.';
      elEngineError.classList.remove('hidden');
      setLoading(false, 'Erro de conexão com /api/plan.');
    }
  };

  /* ------------------------------------------------------------------
     6. Eventos de UI e Inicialização
  ------------------------------------------------------------------ */
  [elDias, elPesoFut, elPesoTur, elPesoGas].forEach((input) => {
    input.addEventListener('input', updateSliderLabels);
  });

  elPlanForm.addEventListener('submit', (event) => {
    event.preventDefault();
    state.activeScenarioId = null;
    elActiveScenarioBadge.classList.add('hidden');
    renderScenarioButtons();
    runPlan(readFormPayload(), true);
  });

  elItinerarySelect.addEventListener('change', (event) => {
    handleSelectItineraryCity(event.target.value);
  });

  if (elBtnCopyCmd) {
    elBtnCopyCmd.addEventListener('click', async () => {
      const cmd = elCmdPreview.textContent || '';
      if (!cmd || cmd === 'Aguardando consulta...') return;
      try {
        await navigator.clipboard.writeText(cmd);
        elBtnCopyCmd.textContent = 'Comando copiado';
        window.setTimeout(() => {
          elBtnCopyCmd.textContent = 'Copiar comando swipl';
        }, 1800);
      } catch {
        elBtnCopyCmd.textContent = 'Selecione e copie manualmente';
      }
    });
  }

  // Inicialização: status + catálogo + execução inicial do cenário Nordeste (Ba-Vi)
  updateSliderLabels();
  renderScenarioButtons();
  Promise.all([loadStatus(), loadCatalog()]).then(() => {
    const initialScenario = SCENARIOS[1]; // Nordeste: Ba-Vi em Salvador (15/05/2026)
    state.activeScenarioId = initialScenario.id;
    applyParamsToForm(initialScenario.params);
    renderScenarioButtons();
    elActiveScenarioBadge.textContent = `Cenário ativo: ${initialScenario.tag} — ${initialScenario.title}`;
    elActiveScenarioBadge.classList.remove('hidden');
    runPlan(initialScenario.params, false);
  });
})();
