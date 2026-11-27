import { useEffect, useMemo, useState, type ReactNode, type ChangeEvent } from 'react'
import {
  ArrowRight, BarChart3, BookOpen, Brain, CheckCircle2, ChevronRight,
  CircleHelp, GraduationCap, Home, Map as MapIcon, Menu, Play, RefreshCw,
  Sparkles, Target, UserRound, X, Zap, Database, CircleAlert, ExternalLink, FileText,
} from 'lucide-react'
import questionBank from './data/questoes-mindset.json'
import officialBank from './data/questoes-oficiais.json'
import { isSupabaseConfigured, supabase } from './lib/supabase'

type Area = 'Matemática' | 'Linguagens' | 'Ciências da Natureza'
type Role = 'inicial' | 'complementar'
type Question = {
  id: string
  role: Role
  area: Area
  topic: string
  scope?: string
  skill?: string
  difficulty?: string
  question: string
  command?: string
  options: string[]
  trigger_ids?: string[]
  source_type?: string
  source_note?: string
  reference_alignment?: string
  correct_index?: number
  explanation?: string
  official_ref?: OfficialQuestionRef
}
type Answer = { questionId: string; selectedIndex: number }
type TopicResult = { area: Area; topic: string; correct: number; total: number; score: number }
type ResultSummary = {
  attempt_id?: string
  status?: string
  overall_score: number
  correct_count: number
  total_questions: number
  area_scores: Partial<Record<Area, number>>
  topic_results: TopicResult[]
  followup_question_ids?: string[]
  started_at?: string
  completed_at?: string
  finished_at?: string
}
type HistoryItem = ResultSummary & { id?: string; created_at?: string }
type DatabaseMode = 'local' | 'supabase' | 'warning'
type Stage = 'idle' | 'initial' | 'complementary' | 'done'

const areas: Area[] = ['Matemática', 'Linguagens', 'Ciências da Natureza']
const areaOrder: Record<Area, number> = { 'Matemática': 0, 'Linguagens': 1, 'Ciências da Natureza': 2 }
type OfficialQuestionRef = {
  id: string; role: Role; area: Area; topic: string; year: number; application: string; day: number;
  booklet: string; question_number: number; scope: string; skill_summary: string; official_source: string;
  official_source_page_url: string; official_proof_url: string; official_answer_key_url: string; external_item_url: string; note: string; active?: boolean;
  statement?: string; command?: string; options?: string[]; figure_data?: { type: 'table'; title?: string; columns: string[]; rows: string[][] } | { type: 'bar'; x_label: string; y_label: string; points: { label: string; value: number }[] };
  attribution?: string; license_url?: string;
}
const localOfficialRefs = officialBank as unknown as OfficialQuestionRef[]
function sortOfficialReferences(refs: OfficialQuestionRef[]): OfficialQuestionRef[] {
  return [...refs].sort((a, b) => {
    const roleOrder = (a.role === 'inicial' ? 0 : 1) - (b.role === 'inicial' ? 0 : 1)
    if (roleOrder) return roleOrder
    const areaDifference = areaOrder[a.area] - areaOrder[b.area]
    return areaDifference || a.question_number - b.question_number
  })
}
function officialReferenceToQuestion(ref: OfficialQuestionRef): Question {
  return {
    id: ref.id, role: ref.role, area: ref.area, topic: ref.topic, scope: ref.scope,
    skill: ref.skill_summary, difficulty: 'questão oficial',
    question: ref.statement ?? `Questão oficial do ENEM ${ref.year}, ${ref.day}º dia, ${ref.booklet}, questão ${ref.question_number}.`,
    command: ref.command,
    options: ref.options?.length === 5 ? ref.options : ['Alternativa A', 'Alternativa B', 'Alternativa C', 'Alternativa D', 'Alternativa E'],
    source_type: 'referencia_oficial_inep', source_note: 'Questão oficial do ENEM com atribuição ao INEP.',
    official_ref: ref,
  }
}
const navItems = [
  { id: 'inicio', label: 'Início', icon: Home },
  { id: 'diagnostico', label: 'Diagnóstico', icon: CircleHelp },
  { id: 'mapa', label: 'Meu mapa', icon: MapIcon },
  { id: 'trilha', label: 'Minha trilha', icon: Target },
  { id: 'conteudos', label: 'Conteúdos', icon: BookOpen },
  { id: 'questoes-oficiais', label: 'Questões ENEM', icon: ExternalLink },
  { id: 'progresso', label: 'Progresso', icon: BarChart3 },
]
const localQuestions = questionBank as { initial_questions: Question[]; complementary_questions: Question[] }
const localInitialQuestions = sortQuestions(localQuestions.initial_questions)
const localComplementaryQuestions = sortQuestions(localQuestions.complementary_questions)
const localQuestionById: Record<string, Question> = Object.fromEntries([...localInitialQuestions, ...localComplementaryQuestions].map((q) => [q.id, q]))
const studyDescriptions: Record<string, string> = {
  'Porcentagem': 'Revise como calcular aumentos e descontos percentuais em situações do cotidiano.',
  'Equação do 1º grau': 'Pratique igualdade, operações inversas e isolamento da incógnita.',
  'Função afim e modelagem': 'Relacione situações do cotidiano a expressões do tipo f(x) = ax + b.',
  'Área de figuras planas': 'Revise fórmulas de área e unidades de medida.',
  'Estatística e média aritmética': 'Pratique média, leitura de tabelas e interpretação de dados.',
  'Probabilidade simples': 'Revise casos favoráveis, casos possíveis e experimentos equiprováveis.',
  'Interpretação e inferência': 'Procure pistas no texto e separe informações explícitas de conclusões inferidas.',
  'Gênero textual e finalidade': 'Identifique público-alvo, contexto e objetivo comunicativo do texto.',
  'Tese e argumentação': 'Localize a ideia defendida e os argumentos usados para sustentá-la.',
  'Linguagem figurada': 'Analise o efeito de sentido de metáforas e outras expressões figuradas.',
  'Variação linguística': 'Estude variações regionais, sociais e contextuais da língua.',
  'Intertextualidade e efeito de sentido': 'Observe como um texto retoma e transforma expressões ou referências conhecidas.',
  'Ecologia e fluxo de energia': 'Revise cadeias alimentares, níveis tróficos e fluxo de energia.',
  'Genética mendeliana': 'Pratique genótipos, alelos dominantes e recessivos e cruzamentos simples.',
  'Concentração comum de soluções': 'Revise massa por volume e conversão entre mL e L.',
  'Química orgânica: funções': 'Identifique grupos funcionais em estruturas orgânicas simples.',
  'Eletricidade: Lei de Ohm': 'Relacione tensão, corrente e resistência usando V = R × I.',
  'Energia elétrica e kWh': 'Calcule o consumo com potência em kW multiplicada pelo tempo em horas.',
}

function sortQuestions(questions: Question[]): Question[] {
  return [...questions].sort((a, b) => {
    const areaDifference = areaOrder[a.area] - areaOrder[b.area]
    if (areaDifference !== 0) return areaDifference
    const numberA = Number(a.id.split('-').slice(-1)[0]) || 0
    const numberB = Number(b.id.split('-').slice(-1)[0]) || 0
    return numberA - numberB
  })
}
function getSessionId(): string {
  const key = 'mindset:session-id'
  let value = localStorage.getItem(key)
  if (!value) {
    value = typeof crypto !== 'undefined' && 'randomUUID' in crypto
      ? crypto.randomUUID()
      : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
          const r = Math.random() * 16 | 0
          return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16)
        })
    localStorage.setItem(key, value)
  }
  return value
}
function readLocalHistory(): HistoryItem[] {
  try { return JSON.parse(localStorage.getItem('mindset:history') || '[]') as HistoryItem[] } catch { return [] }
}
function readLastSummary(): ResultSummary | null {
  try { return JSON.parse(localStorage.getItem('mindset:last-result') || 'null') as ResultSummary | null } catch { return null }
}
function asSummary(value: any): ResultSummary {
  const areaScores: Partial<Record<Area, number>> = value?.area_scores ?? value?.areaScores ?? {}
  const topicResults: TopicResult[] = Array.isArray(value?.topic_results) ? value.topic_results : []
  return {
    attempt_id: value?.attempt_id,
    status: value?.status,
    overall_score: Number(value?.overall_score ?? 0),
    correct_count: Number(value?.correct_count ?? 0),
    total_questions: Number(value?.total_questions ?? 0),
    area_scores: areaScores,
    topic_results: topicResults,
    followup_question_ids: value?.followup_question_ids ?? [],
    started_at: value?.started_at,
    completed_at: value?.completed_at,
    finished_at: value?.finished_at ?? value?.completed_at ?? new Date().toISOString(),
  }
}
function makeLocalSummary(answers: Answer[], attemptId?: string): ResultSummary {
  const scored = answers.flatMap((answer) => {
    const q = localQuestionById[answer.questionId]
    return q && q.correct_index !== undefined ? [{ q, correct: answer.selectedIndex === q.correct_index }] : []
  })
  const topicResults: TopicResult[] = []
  const groups = new Map<string, { area: Area; topic: string; correct: number; total: number }>()
  for (const item of scored) {
    const key = `${item.q.area}::${item.q.topic}`
    const group = groups.get(key) ?? { area: item.q.area, topic: item.q.topic, correct: 0, total: 0 }
    group.total += 1
    if (item.correct) group.correct += 1
    groups.set(key, group)
  }
  groups.forEach((group) => topicResults.push({ ...group, score: Math.round(group.correct / group.total * 100) }))
  const areaScores: Partial<Record<Area, number>> = {}
  for (const area of areas) {
    const selected = scored.filter((item) => item.q.area === area)
    if (selected.length) areaScores[area] = Math.round(selected.filter((item) => item.correct).length / selected.length * 100)
  }
  const correctCount = scored.filter((item) => item.correct).length
  return {
    attempt_id: attemptId,
    status: 'completed',
    overall_score: scored.length ? Math.round(correctCount / scored.length * 100) : 0,
    correct_count: correctCount,
    total_questions: scored.length,
    area_scores: areaScores,
    topic_results: topicResults.sort((a, b) => a.score - b.score),
    finished_at: new Date().toISOString(),
  }
}
function saveLocalHistory(summary: ResultSummary) {
  localStorage.setItem('mindset:last-result', JSON.stringify(summary))
  const entry: HistoryItem = { ...summary, id: summary.attempt_id ?? `local-${Date.now()}`, created_at: summary.finished_at ?? new Date().toISOString() }
  const next = [entry, ...readLocalHistory().filter((old) => old.id !== entry.id)].slice(0, 20)
  localStorage.setItem('mindset:history', JSON.stringify(next))
  return next
}

function App() {
  const [sessionId] = useState<string>(() => getSessionId())
  const [page, setPage] = useState('inicio')
  const [menuOpen, setMenuOpen] = useState(false)
  const [initialQuestions, setInitialQuestions] = useState<Question[]>(localInitialQuestions)
  const [complementaryQuestions, setComplementaryQuestions] = useState<Question[]>(localComplementaryQuestions)
  const [databaseMode, setDatabaseMode] = useState<DatabaseMode>('local')
  const [databaseMessage, setDatabaseMessage] = useState('Modo local: as questões de demonstração estão disponíveis.')
  const [questionsLoading, setQuestionsLoading] = useState(true)
  const [stage, setStage] = useState<Stage>('idle')
  const [activeQuestions, setActiveQuestions] = useState<Question[]>(localInitialQuestions)
  const [questionIndex, setQuestionIndex] = useState(0)
  const [answers, setAnswers] = useState<Answer[]>([])
  const [initialAnswers, setInitialAnswers] = useState<Answer[]>([])
  const [selected, setSelected] = useState<number | null>(null)
  const [processing, setProcessing] = useState(false)
  const [attemptId, setAttemptId] = useState<string | undefined>(undefined)
  const [resultSummary, setResultSummary] = useState<ResultSummary | null>(() => readLastSummary())
  const [history, setHistory] = useState<HistoryItem[]>(() => readLocalHistory())
  const [completedTopics, setCompletedTopics] = useState<string[]>(() => {
    try { return JSON.parse(localStorage.getItem('mindset:completed-topics') || '[]') as string[] } catch { return [] }
  })
  const [contentArea, setContentArea] = useState<Area | 'Todas'>('Todas')
  const [officialRefs, setOfficialRefs] = useState<OfficialQuestionRef[]>(localOfficialRefs)
  const [officialRefsOnline, setOfficialRefsOnline] = useState(false)
  const [officialModeActive, setOfficialModeActive] = useState(false)
  const [officialArea, setOfficialArea] = useState<Area | 'Todas'>('Todas')
  const [officialRole, setOfficialRole] = useState<Role | 'Todas'>('Todas')

  const allQuestions = useMemo(() => [...initialQuestions, ...complementaryQuestions], [initialQuestions, complementaryQuestions])

  useEffect(() => {
    let cancelled = false
    async function initialize() {
      if (!isSupabaseConfigured || !supabase) {
        setDatabaseMode('local')
        setDatabaseMessage('Modo local: configure o .env e execute supabase-mindset.sql para conectar ao Supabase.')
        setQuestionsLoading(false)
        return
      }
      try {
        const { data, error } = await supabase.from('mindset_questions')
          .select('id, role, area, topic, scope, skill, difficulty, question, options, trigger_ids, source_type, source_note, reference_alignment')
        if (error) throw error
        const rows: Question[] = (data ?? []).map((row: any): Question => ({
          id: String(row.id), role: row.role, area: row.area, topic: row.topic,
          scope: row.scope, skill: row.skill, difficulty: row.difficulty,
          question: row.question, options: Array.isArray(row.options) ? row.options : [],
          trigger_ids: row.trigger_ids ?? [], source_type: row.source_type,
          source_note: row.source_note, reference_alignment: row.reference_alignment,
        }))
        const initial = sortQuestions(rows.filter((q) => q.role === 'inicial'))
        const followups = sortQuestions(rows.filter((q) => q.role === 'complementar'))
        const counts = areas.map((area) => initial.filter((q) => q.area === area).length)
        if (initial.length !== 18 || followups.length !== 6 || counts.some((count) => count !== 6)) {
          throw new Error(`Esperava 18 questões iniciais e 6 complementares (6 por área). Recebi ${initial.length} iniciais e ${followups.length} complementares.`)
        }
        if (cancelled) return
        setInitialQuestions(initial)
        setComplementaryQuestions(followups)
        setActiveQuestions(initial)
        setDatabaseMode('supabase')
        setDatabaseMessage('Supabase conectado: banco de dados e catálogo de referências oficiais carregados.')
        const [historyData, officialHistoryData] = await Promise.all([
          supabase.rpc('get_mindset_history', { p_session_id: sessionId }),
          supabase.rpc('get_mindset_official_history', { p_session_id: sessionId }),
        ])
        if (!cancelled) {
          const allHistory: HistoryItem[] = []
          if (!historyData.error && Array.isArray(historyData.data)) allHistory.push(...historyData.data.map((item: any) => ({ ...asSummary(item), id: item.attempt_id, created_at: item.started_at ?? item.completed_at })))
          if (!officialHistoryData.error && Array.isArray(officialHistoryData.data)) allHistory.push(...officialHistoryData.data.map((item: any) => ({ ...asSummary(item), id: item.attempt_id, created_at: item.started_at ?? item.completed_at })))
          allHistory.sort((a, b) => new Date(b.completed_at ?? b.finished_at ?? b.created_at ?? 0).getTime() - new Date(a.completed_at ?? a.finished_at ?? a.created_at ?? 0).getTime())
          setHistory(allHistory.slice(0, 20))
        }
      } catch (error) {
        if (cancelled) return
        console.error('Falha ao iniciar o Mindset com Supabase:', error)
        setDatabaseMode('warning')
        setDatabaseMessage('Supabase não respondeu como esperado. O site continuará em modo local; confira .env e o SQL.')
        setInitialQuestions(localInitialQuestions)
        setComplementaryQuestions(localComplementaryQuestions)
        setActiveQuestions(localInitialQuestions)
      } finally {
        if (!cancelled) setQuestionsLoading(false)
      }
    }
    void initialize()
    return () => { cancelled = true }
  }, [sessionId])

  useEffect(() => {
    let cancelled = false
    async function loadOfficialReferences() {
      if (!isSupabaseConfigured || !supabase) return
      try {
        const { data, error } = await supabase.from('mindset_official_question_refs')
          .select('id, role, area, topic, year, application, day, booklet, question_number, scope, skill_summary, official_source, official_source_page_url, official_proof_url, official_answer_key_url, external_item_url, note, active, statement, command, options, figure_data, attribution, license_url')
          .eq('active', true)
          .order('id')
        if (error) throw error
        if (data && data.length >= 24 && !cancelled) {
          setOfficialRefs(data as OfficialQuestionRef[])
          setOfficialRefsOnline(true)
        }
      } catch (error) {
        console.warn('Catálogo de referências oficiais usando os dados locais.', error)
      }
    }
    void loadOfficialReferences()
    return () => { cancelled = true }
  }, [])

  const go = (next: string) => {
    setPage(next)
    setMenuOpen(false)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  async function startDiagnostic() {
    if (questionsLoading || processing) return

    // O diagnóstico usa exclusivamente questões autorais carregadas de
    // public.mindset_questions. O catálogo oficial do ENEM é independente.
    if (databaseMode !== 'supabase' || !supabase) {
      setDatabaseMode('warning')
      setDatabaseMessage('Não foi possível iniciar: conecte o Supabase para carregar as questões do diagnóstico.')
      return
    }

    if (initialQuestions.length !== 18 || complementaryQuestions.length !== 6) {
      setDatabaseMode('warning')
      setDatabaseMessage('O banco precisa conter 18 questões iniciais e 6 complementares em public.mindset_questions.')
      return
    }

    setProcessing(true)
    try {
      const { data, error } = await supabase.rpc('start_mindset_attempt', { p_session_id: sessionId })
      if (error) throw error
      if (!data) throw new Error('A função start_mindset_attempt não retornou o identificador da avaliação.')

      setOfficialModeActive(false)
      setAttemptId(String(data))
      setActiveQuestions(initialQuestions)
      setStage('initial')
      setQuestionIndex(0)
      setAnswers([])
      setInitialAnswers([])
      setSelected(null)
      setResultSummary(null)
      go('diagnostico')
    } catch (error) {
      console.error('Não foi possível iniciar tentativa no Supabase:', error)
      const detail = (error as { message?: string })?.message ?? String(error)
      setDatabaseMode('warning')
      setDatabaseMessage(`Não foi possível iniciar a avaliação no Supabase: ${detail}`)
    } finally {
      setProcessing(false)
    }
  }

  async function finalizeLocal(allAnswers: Answer[]) {
    const summary = makeLocalSummary(allAnswers, attemptId)
    setResultSummary(summary)
    setStage('done')
    setHistory(saveLocalHistory(summary))
  }

  async function finalizeRemote(summaryValue: any) {
    const summary = asSummary(summaryValue)
    setResultSummary(summary)
    setStage('done')
    localStorage.setItem('mindset:last-result', JSON.stringify(summary))
    try {
      if (supabase) {
        const [standardHistory, officialHistory] = await Promise.all([
          supabase.rpc('get_mindset_history', { p_session_id: sessionId }),
          supabase.rpc('get_mindset_official_history', { p_session_id: sessionId }),
        ])
        const combined: HistoryItem[] = []
        if (!standardHistory.error && Array.isArray(standardHistory.data)) combined.push(...standardHistory.data.map((item: any) => ({ ...asSummary(item), id: item.attempt_id, created_at: item.started_at ?? item.completed_at })))
        if (!officialHistory.error && Array.isArray(officialHistory.data)) combined.push(...officialHistory.data.map((item: any) => ({ ...asSummary(item), id: item.attempt_id, created_at: item.started_at ?? item.completed_at })))
        if (combined.length) {
          combined.sort((a, b) => new Date(b.completed_at ?? b.finished_at ?? b.created_at ?? 0).getTime() - new Date(a.completed_at ?? a.finished_at ?? a.created_at ?? 0).getTime())
          setHistory(combined.slice(0,20))
          return
        }
      }
    } catch (error) {
      console.warn('Histórico remoto ainda indisponível.', error)
    }
    setHistory(saveLocalHistory(summary))
  }

  async function handleQuestionAnswer() {
    if (selected === null || processing) return
    const question = activeQuestions[questionIndex]
    if (!question) return
    const nextAnswers = [...answers, { questionId: question.id, selectedIndex: selected }]
    setAnswers(nextAnswers)
    setSelected(null)
    if (questionIndex < activeQuestions.length - 1) {
      setQuestionIndex((current) => current + 1)
      return
    }
    setProcessing(true)
    try {
      if (officialModeActive) {
        if (!supabase || !attemptId) throw new Error('Diagnóstico oficial precisa de conexão ativa e identificador de tentativa.')
        const submittedAnswers = nextAnswers.map((answer) => ({ question_id: answer.questionId, selected_option: String.fromCharCode(65 + answer.selectedIndex) }))
        if (stage === 'initial') {
          const { data, error } = await supabase.rpc('submit_mindset_official_initial_answers', {
            p_attempt_id: attemptId, p_session_id: sessionId, p_answers: submittedAnswers,
          })
          if (error) throw error
          const followupIds = Array.isArray(data?.followup_question_ids) ? data.followup_question_ids as string[] : []
          const followups = sortOfficialReferences(followupIds.map((id) => officialRefs.find((q) => q.id === id)).filter((q): q is OfficialQuestionRef => Boolean(q))).map(officialReferenceToQuestion)
          setInitialAnswers(nextAnswers)
          if (followups.length) {
            setActiveQuestions(followups)
            setAnswers([])
            setQuestionIndex(0)
            setStage('complementary')
          } else {
            await finalizeRemote(data)
          }
        } else if (stage === 'complementary') {
          const { data, error } = await supabase.rpc('submit_mindset_official_followup_answers', {
            p_attempt_id: attemptId, p_session_id: sessionId, p_answers: submittedAnswers,
          })
          if (error) throw error
          await finalizeRemote(data)
        }
      } else if (stage === 'initial') {
        if (!supabase || !attemptId) throw new Error('A avaliação não possui conexão ou identificador válido no Supabase.')
        const { data, error } = await supabase.rpc('submit_mindset_initial_answers', {
          p_attempt_id: attemptId, p_session_id: sessionId,
          p_answers: nextAnswers.map((answer) => ({ question_id: answer.questionId, selected_index: answer.selectedIndex })),
        })
        if (error) throw error
        const returned = asSummary(data)
        const followupIds = Array.isArray(data?.followup_question_ids) ? data.followup_question_ids as string[] : []
        const followups = followupIds.map((id) => complementaryQuestions.find((q) => q.id === id)).filter((q): q is Question => Boolean(q))
        setInitialAnswers(nextAnswers)
        if (followups.length) {
          setActiveQuestions(followups)
          setAnswers([])
          setQuestionIndex(0)
          setStage('complementary')
        } else {
          await finalizeRemote(returned)
        }
      } else if (stage === 'complementary') {
        if (!supabase || !attemptId) throw new Error('A avaliação não possui conexão ou identificador válido no Supabase.')
        const { data, error } = await supabase.rpc('submit_mindset_followup_answers', {
          p_attempt_id: attemptId, p_session_id: sessionId,
          p_answers: nextAnswers.map((answer) => ({ question_id: answer.questionId, selected_index: answer.selectedIndex })),
        })
        if (error) throw error
        await finalizeRemote(data)
      }
    } catch (error) {
      console.error('Erro ao processar diagnóstico no Supabase:', error)
      const detail = (error as { message?: string })?.message ?? String(error)
      setDatabaseMode('warning')
      setDatabaseMessage(`Não foi possível salvar as respostas no Supabase: ${detail}. Sua resposta foi mantida; tente novamente.`)
      // Permite tentar enviar novamente a última resposta, sem trocar para banco local.
      setAnswers(answers)
      setSelected(selected)
    } finally {
      setProcessing(false)
    }
  }

  const lastSummary = resultSummary ?? history[0] ?? null
  const completeTopic = (topic: string) => {
    const next = completedTopics.includes(topic) ? completedTopics.filter((item) => item !== topic) : [...completedTopics, topic]
    setCompletedTopics(next)
    localStorage.setItem('mindset:completed-topics', JSON.stringify(next))
  }

  return (
    <div className="app-shell">
      <header className="topbar">
        <button className="brand" onClick={() => go('inicio')} aria-label="Ir para início">
          <span className="brand-mark"><Brain size={20} /></span><span>mindset<span className="dot">.</span></span>
        </button>
        <nav className="desktop-nav">
          {navItems.map((item) => { const Icon = item.icon; return <button key={item.id} className={page === item.id ? 'nav-link active' : 'nav-link'} onClick={() => go(item.id)}><Icon size={17} />{item.label}</button> })}
        </nav>
        <div className="top-actions">
          <button className="profile-btn" onClick={() => go('perfil')}><UserRound size={18} /><span>Meu perfil</span></button>
          <button className="menu-btn" onClick={() => setMenuOpen((value) => !value)} aria-label="Abrir menu">{menuOpen ? <X /> : <Menu />}</button>
        </div>
      </header>
      {menuOpen && <div className="mobile-menu">{navItems.map((item) => { const Icon = item.icon; return <button key={item.id} onClick={() => go(item.id)}><Icon size={18} />{item.label}</button> })}<button onClick={() => go('perfil')}><UserRound size={18} />Meu perfil</button></div>}
      <main>
        {databaseMode !== 'supabase' && (
          <div className={`connection-banner ${databaseMode === 'warning' ? 'warning' : ''}`} role="status">
            <span className="connection-dot" />{questionsLoading ? 'Conferindo banco de questões…' : databaseMessage}
          </div>
        )}
        {page === 'inicio' && <HomePage startDiagnostic={startDiagnostic} go={go} loading={questionsLoading} latest={lastSummary} />}
        {page === 'diagnostico' && <DiagnosticPage stage={stage} question={activeQuestions[questionIndex]} questionIndex={questionIndex} total={activeQuestions.length} selected={selected} setSelected={setSelected} onStart={startDiagnostic} onAnswer={handleQuestionAnswer} processing={processing} result={resultSummary} go={go} />}
        {page === 'mapa' && <MapPage summary={lastSummary} go={go} />}
        {page === 'trilha' && <TrailPage summary={lastSummary} completedTopics={completedTopics} onToggle={completeTopic} go={go} />}
        {page === 'conteudos' && <ContentPage questions={allQuestions} selectedArea={contentArea} setSelectedArea={setContentArea} completedTopics={completedTopics} onToggle={completeTopic} go={go} />}
        {page === 'questoes-oficiais' && <OfficialQuestionsPage refs={officialRefs} online={officialRefsOnline} areaFilter={officialArea} setAreaFilter={setOfficialArea} roleFilter={officialRole} setRoleFilter={setOfficialRole} />}
        {page === 'progresso' && <ProgressPage history={history} summary={lastSummary} go={go} />}
        {page === 'perfil' && <ProfilePage sessionId={sessionId} mode={databaseMode} />}
      </main>
      <footer className="app-footer">Mindset · Protótipo educacional para preparação personalizada para o ENEM.</footer>
    </div>
  )
}

function HomePage({ startDiagnostic, go, loading, latest }: { startDiagnostic: () => void; go: (page: string) => void; loading: boolean; latest: ResultSummary | null }) {
  return <>
    <section className="hero">
      <div className="hero-copy">
        <div className="eyebrow"><Sparkles size={15} /> Preparação personalizada para o ENEM</div>
        <h1>Estude o que você <span>realmente precisa.</span></h1>
        <p>O Mindset identifica possíveis lacunas de conhecimento e transforma seu desempenho em uma trilha de estudos personalizada.</p>
        <div className="hero-actions"><button className="primary-btn" onClick={startDiagnostic} disabled={loading}>{loading ? 'Carregando questões…' : 'Fazer diagnóstico'} <ArrowRight size={18} /></button><button className="secondary-btn" onClick={() => go('mapa')}>Ver meu mapa</button></div>
        <div className="trust-row"><span><CheckCircle2 size={16} /> Matemática</span><span><CheckCircle2 size={16} /> Linguagens</span><span><CheckCircle2 size={16} /> Natureza</span></div>
      </div>
      <div className="hero-card">
        <div className="mini-header"><span>Seu mapa de conhecimento</span><span className="status-pill">{latest ? 'Seu último resultado' : 'Pronto para começar'}</span></div>
        <div className="score-big"><strong>{latest ? `${latest.overall_score}%` : '—'}</strong><span>{latest ? `em ${latest.total_questions} questões respondidas` : 'Faça o diagnóstico para ver seu resultado'}</span></div>
        <div className="mini-bars">{areas.map((area) => <MiniBar key={area} label={area === 'Ciências da Natureza' ? 'Natureza' : area} value={latest?.area_scores[area] ?? 0} empty={!latest?.area_scores[area] && latest?.area_scores[area] !== 0} />)}</div>
        <button className="focus-box focus-button" onClick={() => go('trilha')}><div className="focus-icon"><Target size={18} /></div><div><small>Próximo foco sugerido</small><strong>{latest?.topic_results.filter((item) => item.score < 75).sort((a, b) => a.score - b.score)[0]?.topic ?? 'Faça seu diagnóstico'}</strong><span>{latest ? 'Baseado no último resultado' : 'O Mindset recomendará conteúdos após a avaliação'}</span></div><ChevronRight size={18} /></button>
      </div>
    </section>
    <section className="section">
      <div className="section-heading"><div><span className="section-kicker">Como funciona</span><h2>Do diagnóstico ao progresso.</h2></div><p>O sistema acompanha seu desempenho e direciona os próximos passos.</p></div>
      <div className="steps-grid"><Step number="01" icon={<CircleHelp />} title="Diagnóstico" text="Responda questões das três áreas para identificar possíveis lacunas." /><Step number="02" icon={<MapIcon />} title="Mapa" text="Visualize seus resultados por área e conteúdo." /><Step number="03" icon={<Target />} title="Trilha" text="Receba sugestões de conteúdos prioritários para estudar." /><Step number="04" icon={<BarChart3 />} title="Evolução" text="Registre suas avaliações e acompanhe resultados anteriores." /></div>
    </section>
    <section className="cta-section"><div><span className="section-kicker">Comece pelo que importa</span><h2>Seu próximo estudo pode ser mais direcionado.</h2></div><button className="primary-btn" onClick={startDiagnostic} disabled={loading}>Começar diagnóstico <ArrowRight size={18} /></button></section>
  </>
}

function DiagnosticPage({ stage, question, questionIndex, total, selected, setSelected, onStart, onAnswer, processing, result, go }: {
  stage: Stage; question?: Question; questionIndex: number; total: number; selected: number | null; setSelected: (value: number | null) => void;
  onStart: () => void; onAnswer: () => void; processing: boolean; result: ResultSummary | null; go: (page: string) => void
}) {
  if (stage === 'idle') return <div className="page-wrap narrow"><div className="page-title"><span className="section-kicker">Diagnóstico inicial</span><h1>Descubra como está sua preparação.</h1><p>A triagem investiga pré-requisitos anteriores e conteúdos importantes para o ENEM.</p></div><div className="info-card diagnostic-intro"><div className="large-icon"><Brain /></div><h2>Diagnóstico Mindset</h2><p>São 18 questões, seis por área. Se as respostas apontarem dificuldades específicas, o sistema poderá apresentar até seis questões complementares.</p><div className="diag-meta"><span>18 questões iniciais</span><span>Até 24 no total</span><span>3 áreas</span></div><button className="primary-btn full" onClick={onStart}>Começar agora <ArrowRight size={18} /></button></div></div>
  if (stage === 'done' && result) return <div className="page-wrap narrow"><div className="page-title"><span className="section-kicker">Diagnóstico concluído</span><h1>Seu ponto de partida está pronto.</h1><p>Este resultado é uma triagem inicial e indica conteúdos para investigar; não comprova domínio definitivo de um assunto.</p></div><div className="result-card"><div className="result-score"><strong>{result.overall_score}%</strong><span>{result.correct_count} acertos em {result.total_questions} questões</span></div><div className="result-grid">{areas.map((area) => <ResultItem key={area} label={area === 'Ciências da Natureza' ? 'Natureza' : area} value={result.area_scores[area] === undefined ? '—' : `${result.area_scores[area]}%`} tone={toneFor(result.area_scores[area])} />)}</div><div className="recommendation"><Zap size={19} /><div><strong>Conteúdos para investigar primeiro</strong><span>{getPriorities(result).map((item) => item.topic).slice(0, 3).join(' · ') || 'Continue praticando para confirmar sua aprendizagem.'}</span></div></div><div className="hero-actions"><button className="primary-btn" onClick={() => go('mapa')}>Ver meu mapa <MapIcon size={17} /></button><button className="secondary-btn" onClick={() => go('trilha')}>Abrir minha trilha</button><button className="secondary-btn" onClick={onStart}><RefreshCw size={16} /> Refazer diagnóstico</button></div></div></div>
  if (!question) return <div className="page-wrap"><div className="info-card">Não foi possível carregar a questão atual. Volte ao início e tente novamente.</div></div>
  const phaseText = question.role === 'complementar' ? 'Questão complementar' : 'Questão inicial'
  return <div className="page-wrap narrow"><div className="question-top"><div><span className="section-kicker">{question.area} · {phaseText}</span><h1>Diagnóstico</h1></div><span className="question-count">{questionIndex + 1} / {total}</span></div><div className="progress-track"><div className="progress-fill" style={{ width: `${((questionIndex + 1) / total) * 100}%` }} /></div><div className="question-card"><span className="topic-tag">{question.topic}</span>{question.official_ref ? <div className="official-diagnostic-reference"><h2>ENEM {question.official_ref.year} · questão {question.official_ref.question_number}</h2><p className="official-reference">{question.official_ref.day}º dia · {question.official_ref.booklet} · {question.area}</p><p className="question-statement">{question.question}</p>{question.official_ref.figure_data && <OfficialFigure data={question.official_ref.figure_data} />}{question.command && <p className="question-command">{question.command}</p>}<p className="official-attribution">Fonte: INEP — ENEM {question.official_ref.year}. A questão e suas alternativas são exibidas aqui; use o link para conferir a prova oficial.</p><a className="text-btn official-source-link" href={question.official_ref.official_proof_url} target="_blank" rel="noreferrer"><FileText size={15}/> Conferir no caderno oficial do INEP <ExternalLink size={13}/></a></div> : <h2>{question.question}</h2>}<div className="options">{question.options.map((option, index) => <button key={`${question.id}-${index}`} className={selected === index ? 'option selected' : 'option'} onClick={() => setSelected(index)}><span className="option-letter">{String.fromCharCode(65 + index)}</span>{option}</button>)}</div><button className="primary-btn full" disabled={selected === null || processing} onClick={onAnswer}>{processing ? 'Analisando respostas…' : questionIndex === total - 1 ? question.role === 'complementar' ? 'Finalizar avaliação' : 'Analisar respostas' : 'Próxima questão'} <ArrowRight size={18} /></button></div><p className="helper-note">{question.official_ref ? `Fonte: INEP — ENEM ${question.official_ref.year}, ${question.official_ref.day}º dia, ${question.official_ref.booklet}, questão ${question.official_ref.question_number}.` : `Questão ${question.id}. Fonte: ${question.source_type === 'autoral_mindset' ? 'questão autoral do Mindset' : question.source_note ?? 'fonte não informada'}.`}</p></div>
}

function MapPage({ summary, go }: { summary: ResultSummary | null; go: (page: string) => void }) {
  const topicResults = summary?.topic_results ?? []
  return <div className="page-wrap"><div className="page-title"><span className="section-kicker">Meu mapa</span><h1>Veja onde você está e para onde ir.</h1><p>O mapa mostra os sinais observados no diagnóstico e os conteúdos que merecem investigação adicional.</p></div>{!summary && <div className="info-card map-empty"><div className="large-icon purple"><MapIcon /></div><div><h2>Seu mapa ainda está vazio</h2><p>Faça o diagnóstico para ver resultados por área e conteúdo.</p><button className="text-btn" onClick={() => go('diagnostico')}>Começar diagnóstico <ArrowRight size={16} /></button></div></div>}<div className="area-grid">{areas.map((area) => { const items = topicResults.filter((item) => item.area === area); const score = summary?.area_scores[area]; return <div className="area-card" key={area}><div className="area-card-top"><div><span className="muted">{area}</span><strong>{score === undefined ? '—' : `${score}%`}</strong></div><span className={`score-dot ${score !== undefined && score >= 75 ? 'good' : 'mid'}`} /></div><div className="bar"><div style={{ width: `${score ?? 0}%` }} /></div><div className="topic-list">{items.length ? items.map((item) => <div className="topic-row" key={`${area}-${item.topic}`}><span>{item.topic}</span><span className={`status ${item.score >= 75 ? 'good' : item.score >= 50 ? 'mid' : 'bad'}`}>{item.score}%</span></div>) : <span className="muted">Sem resultado nesta área.</span>}</div></div> })}</div>{summary && <div className="info-card focus-large"><div className="large-icon purple"><Target /></div><div><span className="section-kicker">Prioridades sugeridas</span><h2>{getPriorities(summary).slice(0, 2).map((item) => item.topic).join(' · ') || 'Continue praticando'}</h2><p>Os conteúdos com menor desempenho são candidatos a revisão e investigação complementar.</p><button className="text-btn" onClick={() => go('trilha')}>Ir para a trilha <ArrowRight size={16} /></button></div></div>}</div>
}

function TrailPage({ summary, completedTopics, onToggle, go }: { summary: ResultSummary | null; completedTopics: string[]; onToggle: (topic: string) => void; go: (page: string) => void }) {
  const priorities = summary ? getPriorities(summary).slice(0, 6) : []
  return <div className="page-wrap narrow"><div className="page-title"><span className="section-kicker">Minha trilha</span><h1>Seu próximo caminho de estudo.</h1><p>A trilha é organizada a partir dos resultados disponíveis. As recomendações são indicativas e podem ser refinadas com revisão pedagógica.</p></div>{!summary ? <div className="info-card"><CircleAlert className="card-icon"/><div><h2>Faça o diagnóstico primeiro</h2><p>Depois da avaliação, o Mindset selecionará os conteúdos com menor desempenho.</p><button className="text-btn" onClick={() => go('diagnostico')}>Começar diagnóstico <ArrowRight size={16}/></button></div></div> : priorities.length === 0 ? <div className="info-card"><CheckCircle2 className="card-icon"/><div><h2>Nenhuma prioridade marcada</h2><p>Não há conteúdos abaixo da faixa inicial de revisão. Continue praticando para confirmar seu domínio.</p><button className="text-btn" onClick={() => go('conteudos')}>Explorar conteúdos <ArrowRight size={16}/></button></div></div> : <div className="trail">{priorities.map((item, index) => <div className={`trail-item ${index === 0 ? 'active' : ''}`} key={`${item.area}-${item.topic}`}><div className="trail-marker">{completedTopics.includes(item.topic) ? '✓' : index + 1}</div><div className="trail-card"><div><span className="topic-tag">{item.area}</span><h3>{item.topic}</h3><p>{studyDescriptions[item.topic] ?? `Revise os conceitos fundamentais de ${item.topic} e pratique com questões contextualizadas.`}</p><span className={`status ${item.score < 50 ? 'bad' : item.score < 75 ? 'mid' : 'good'}`}>Resultado na triagem: {item.score}%</span></div><div className="trail-actions"><button className={completedTopics.includes(item.topic) ? 'secondary-btn small' : 'primary-btn small'} onClick={() => onToggle(item.topic)}>{completedTopics.includes(item.topic) ? 'Marcar pendente' : 'Marcar revisado'}</button><button className="secondary-btn small" onClick={() => go('conteudos')}>Ver conteúdo</button></div></div></div>)}</div>}</div>
}

function ContentPage({ questions, selectedArea, setSelectedArea, completedTopics, onToggle, go }: { questions: Question[]; selectedArea: Area | 'Todas'; setSelectedArea: (area: Area | 'Todas') => void; completedTopics: string[]; onToggle: (topic: string) => void; go: (page: string) => void }) {
  const topicQuestions = questions.filter((q) => q.role === 'inicial' && (selectedArea === 'Todas' || q.area === selectedArea))
  return <div className="page-wrap"><div className="page-title"><span className="section-kicker">Conteúdos</span><h1>Conheça os conteúdos do MVP.</h1><p>O banco inicial é limitado para permitir testar bem o diagnóstico antes de expandir para outras habilidades.</p></div><div className="filter-row"><button className={selectedArea === 'Todas' ? 'filter active' : 'filter'} onClick={() => setSelectedArea('Todas')}>Todas</button>{areas.map((area) => <button key={area} className={selectedArea === area ? 'filter active' : 'filter'} onClick={() => setSelectedArea(area)}>{area}</button>)}</div><div className="content-grid">{topicQuestions.map((q) => <div className="content-card" key={q.id}><div className="content-icon"><BookOpen /></div><span className="section-kicker">{q.area}</span><h2>{q.topic}</h2><p>{q.skill ?? studyDescriptions[q.topic] ?? 'Conteúdo selecionado para o diagnóstico inicial.'}</p><div className="chips"><span>{q.scope === 'pre_requisito' ? 'Pré-requisito' : q.scope?.includes('3ano') ? 'Ligação com o 3º ano' : 'Conteúdo ENEM'}</span><span>{q.difficulty ?? 'diagnóstico'}</span></div><button className={completedTopics.includes(q.topic) ? 'secondary-btn small' : 'text-btn'} onClick={() => onToggle(q.topic)}>{completedTopics.includes(q.topic) ? '✓ Revisado' : 'Marcar como revisado'}</button></div>)}</div><div className="info-card content-warning"><BookOpen className="card-icon"/><div><h2>Como usar os conteúdos</h2><p>Esta versão cataloga os temas e apresenta orientações de revisão; textos de aula completos e materiais adicionais podem ser incorporados ao longo do desenvolvimento.</p><button className="text-btn" onClick={() => go('trilha')}>Voltar à trilha <ArrowRight size={16}/></button></div></div></div>
}


function OfficialQuestionsPage({ refs, online, areaFilter, setAreaFilter, roleFilter, setRoleFilter }: {
  refs: OfficialQuestionRef[]; online: boolean; areaFilter: Area | 'Todas'; setAreaFilter: (value: Area | 'Todas') => void;
  roleFilter: Role | 'Todas'; setRoleFilter: (value: Role | 'Todas') => void
}) {
  const visible = refs.filter((item) => (areaFilter === 'Todas' || item.area === areaFilter) && (roleFilter === 'Todas' || item.role === roleFilter))
  return <div className="page-wrap">
    <div className="page-title"><span className="section-kicker">Catálogo de referências</span><h1>Questões oficiais para aprofundar.</h1><p>Enunciados e alternativas dos itens selecionados aparecem diretamente no Mindset, com referência ao caderno oficial do INEP.</p></div>
    <div className="info-card official-note"><FileText className="card-icon"/><div><h2>{online ? 'Catálogo carregado do Supabase' : 'Catálogo local de referências'}</h2><p>Os enunciados e as alternativas dos itens cadastrados aparecem diretamente no Mindset. Os links do INEP ficam disponíveis para conferência da prova e do gabarito oficiais.</p></div></div>
    <div className="filter-row"><label>Área <select value={areaFilter} onChange={(event: ChangeEvent<HTMLSelectElement>) => setAreaFilter(event.target.value as Area | 'Todas')}><option value="Todas">Todas</option>{areas.map((area) => <option value={area} key={area}>{area}</option>)}</select></label><label>Tipo <select value={roleFilter} onChange={(event: ChangeEvent<HTMLSelectElement>) => setRoleFilter(event.target.value as Role | 'Todas')}><option value="Todas">Todas</option><option value="inicial">Referência inicial</option><option value="complementar">Complementar</option></select></label><span className="muted">{visible.length} referências</span></div>
    <div className="official-grid">{visible.map((item) => <article className="official-card" key={item.id}><div className="official-card-top"><span className="topic-tag">{item.area}</span><span className="kind-pill">{item.role === 'inicial' ? 'Inicial' : 'Complementar'}</span></div><h3>{item.topic}</h3><p className="official-reference">ENEM {item.year} · {item.day}º dia · {item.booklet} · questão {item.question_number}</p><p className="official-skill">{item.skill_summary}</p><details className="official-question-details"><summary>Enunciado e alternativas</summary><p className="question-statement">{item.statement ?? 'O enunciado desta referência ainda não foi cadastrado. Atualize a query de enunciados no Supabase.'}</p>{item.figure_data && <OfficialFigure data={item.figure_data} />}{item.command && <p className="question-command">{item.command}</p>}{item.options && <ol className="official-options-inline" type="A">{item.options.map((option, i) => <li key={i}>{option}</li>)}</ol>}</details><p className="official-attribution">{item.attribution ?? 'Fonte: INEP — Provas e gabaritos do ENEM.'}</p><div className="official-links"><a href={item.official_proof_url} target="_blank" rel="noreferrer">Conferir prova oficial <FileText size={14}/></a><a href={item.official_source_page_url} target="_blank" rel="noreferrer">Página do INEP <ExternalLink size={14}/></a></div></article>)}</div>
    <p className="helper-note">Fonte primária: <a href={refs[0]?.official_source_page_url ?? 'https://www.gov.br/inep/pt-br/areas-de-atuacao/avaliacao-e-exames-educacionais/enem/provas-e-gabaritos'} target="_blank" rel="noreferrer">INEP — Provas e gabaritos do ENEM</a>. Confira sempre o caderno e a numeração antes de usar uma referência em atividades.</p>
  </div>
}

function OfficialFigure({ data }: { data: NonNullable<OfficialQuestionRef['figure_data']> }) {
  if (data.type === 'table') {
    return <div className="official-figure"><p className="figure-title">{data.title}</p><div className="table-scroll"><table className="official-data-table"><thead><tr>{data.columns.map((col) => <th key={col}>{col}</th>)}</tr></thead><tbody>{data.rows.map((row, i) => <tr key={i}>{row.map((cell, j) => <td key={j}>{cell}</td>)}</tr>)}</tbody></table></div></div>
  }
  const max = Math.max(...data.points.map((point) => point.value), 1)
  return <div className="official-figure"><p className="figure-title">{data.y_label}</p><div className="question-bars">{data.points.map((point) => <div className="question-bar-row" key={point.label}><span>{point.label}</span><div className="question-bar-track"><div className="question-bar-fill" style={{ width: `${(point.value / max) * 100}%` }} /></div><strong>{point.value}</strong></div>)}</div><p className="figure-axis-label">{data.x_label}</p></div>
}

function ProgressPage({ history, summary, go }: { history: HistoryItem[]; summary: ResultSummary | null; go: (page: string) => void }) {
  return <div className="page-wrap"><div className="page-title"><span className="section-kicker">Meu progresso</span><h1>Acompanhe suas avaliações.</h1><p>Os resultados aparecem aqui depois que você conclui o diagnóstico. Com Supabase, o histórico é recuperado para a sessão deste navegador.</p></div>{!summary && history.length === 0 ? <div className="info-card"><BarChart3 className="card-icon"/><div><h2>Ainda não há resultados</h2><p>Conclua o diagnóstico para registrar seu primeiro resultado.</p><button className="text-btn" onClick={() => go('diagnostico')}>Começar diagnóstico <ArrowRight size={16}/></button></div></div> : <><div className="progress-dashboard"><div className="progress-main"><span className="section-kicker">Último desempenho</span><strong>{summary ? `${summary.overall_score}%` : '—'}</strong><div className="bar"><div style={{ width: `${summary?.overall_score ?? 0}%` }} /></div><p>{summary ? `${summary.correct_count} acertos em ${summary.total_questions} questões.` : 'Conclua uma avaliação para ver o total.'}</p></div><div className="stat-card"><span>Matemática</span><strong>{summary?.area_scores['Matemática'] === undefined ? '—' : `${summary.area_scores['Matemática']}%`}</strong><small>última avaliação</small></div><div className="stat-card"><span>Linguagens</span><strong>{summary?.area_scores.Linguagens === undefined ? '—' : `${summary.area_scores.Linguagens}%`}</strong><small>última avaliação</small></div><div className="stat-card"><span>Natureza</span><strong>{summary?.area_scores['Ciências da Natureza'] === undefined ? '—' : `${summary.area_scores['Ciências da Natureza']}%`}</strong><small>última avaliação</small></div></div><h2 className="subheading">Histórico de avaliações</h2><div className="history-list">{history.map((item) => <div className="history-item" key={item.id ?? item.attempt_id ?? item.finished_at}><div><strong>{item.overall_score}%</strong><span>{item.correct_count}/{item.total_questions} acertos</span></div><span className="muted">{formatDate(item.completed_at ?? item.finished_at ?? item.created_at)}</span></div>)}</div></>}</div>
}

function ProfilePage({ sessionId, mode }: { sessionId: string; mode: DatabaseMode }) {
  return <div className="page-wrap narrow"><div className="page-title"><span className="section-kicker">Meu perfil</span><h1>Sua sessão de estudos.</h1><p>Esta versão de demonstração identifica a sessão por um código aleatório do navegador, sem cadastro de nome ou e-mail.</p></div><div className="profile-card"><div className="avatar">M</div><div><h2>Estudante Mindset</h2><p>Preparação para o ENEM · sessão local</p></div></div><div className="info-card"><Database className="card-icon"/><div><h2>Estado do banco</h2><p>{mode === 'supabase' ? 'As questões estão sendo carregadas do Supabase.' : mode === 'warning' ? 'Ocorreu um erro de conexão; confira o banner de status e a configuração.' : 'O site está em modo local até o Supabase ser configurado.'}</p><p className="session-code">Código da sessão: {sessionId.slice(0, 8)}…</p></div></div><p className="helper-note">Este MVP não implementa cadastro de contas. O histórico no Supabase utiliza um identificador aleatório armazenado no navegador; para uso público, recomenda-se autenticação e políticas de acesso vinculadas à conta do estudante.</p></div>
}

function MiniBar({ label, value, empty }: { label: string; value: number; empty?: boolean }) { return <div className="mini-bar"><div><span>{label}</span><strong>{empty ? '—' : `${value}%`}</strong></div><div className="bar"><div style={{ width: `${empty ? 0 : value}%` }} /></div></div> }
function Step({ number, icon, title, text }: { number: string; icon: ReactNode; title: string; text: string }) { return <div className="step-card"><div className="step-top"><span>{number}</span><div className="step-icon">{icon}</div></div><h3>{title}</h3><p>{text}</p></div> }
function ResultItem({ label, value, tone }: { label: string; value: string; tone: string }) { return <div className="result-item"><span>{label}</span><strong className={tone}>{value}</strong></div> }
function toneFor(value: number | undefined): string { return value === undefined ? '' : value >= 75 ? 'green' : value >= 50 ? 'yellow' : 'red' }
function getPriorities(summary: ResultSummary): TopicResult[] { return summary.topic_results.filter((item) => item.score < 75).sort((a, b) => a.score - b.score) }
function formatDate(value?: string): string { if (!value) return 'Data não informada'; const parsed = new Date(value); return Number.isNaN(parsed.getTime()) ? value : parsed.toLocaleString('pt-BR', { dateStyle: 'short', timeStyle: 'short' }) }

export default App
