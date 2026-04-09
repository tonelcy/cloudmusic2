import express from 'express'
import cors from 'cors'
import dotenv from 'dotenv'
import OpenAI from 'openai'

dotenv.config()

const app = express()
const port = Number(process.env.PORT || 3000)

app.use(cors())

// Debug route: 回显原始请求体和 headers，方便诊断客户端发送的原始内容
// 放在 express.json 之前，避免全局 JSON 解析器拦截并返回 400
app.post('/debug/echo', express.text({ type: '*/*', limit: '1mb' }), (req, res) => {
  try {
    console.log('[ai-server] /debug/echo headers=', req.headers)
    console.log('[ai-server] /debug/echo rawBody=', req.body)
  } catch (e) {
    console.error('[ai-server] /debug/echo log error', e)
  }
  res.json({ ok: true, headers: req.headers, rawBody: String(req.body) })
})

app.use(express.json({ limit: '1mb' }))

const baseURL = process.env.LLM_BASE_URL
const apiKey = process.env.LLM_API_KEY
const model = process.env.LLM_MODEL || 'gpt-4o-mini'

const client = new OpenAI({
  baseURL,
  apiKey
})

function getSystemPrompt(scene) {
  if (scene === 'search_song') {
    return '你是音乐助手。根据用户描述推荐4首歌曲，每一行包含：歌曲名 - 歌手（推荐理由）。'
  }
  if (scene === 'lyric_analysis') {
    return '你是歌词解析助手。请给出3-5条要点，包含主题、情绪、关键意象。'
  }
  return '你是每日推荐助手。根据用户心情推荐4首歌，并给每首歌一句简短理由。'
}

function toItems(text) {
  return text
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => line.length > 0)
}

function titleByScene(scene) {
  const titleMap = {
    search_song: '智能搜歌结果',
    lyric_analysis: '歌词解析结果',
    daily_reco: '每日推荐结果'
  }
  return titleMap[scene] || 'AI 结果'
}

app.get('/health', (_req, res) => {
  res.json({ ok: true, service: 'ai-server', model })
})

app.post('/api/ai/music-assistant', async (req, res) => {
  try {
    const scene = String(req.body?.scene || 'daily_reco')
    const query = String(req.body?.query || '').trim()
    console.log(`[ai-server] POST /api/ai/music-assistant from ${req.ip} scene=${scene} query=${query.substring(0,100)}`)
    if (!query) {
      return res.status(400).json({
        ok: false,
        message: 'query 不能为空'
      })
    }

    if (!apiKey || apiKey.includes('请替换') || apiKey.includes('your_api_key_here')) {
      return res.status(500).json({
        ok: false,
        message: '后端未配置可用的 LLM_API_KEY，请先修改 ai-server/.env'
      })
    }

    const completion = await client.chat.completions.create({
      model,
      temperature: 0.7,
      messages: [
        { role: 'system', content: getSystemPrompt(scene) },
        { role: 'user', content: query }
      ]
    })

    const content = completion.choices?.[0]?.message?.content || ''
    console.log(`[ai-server] completion received, length=${content.length}`)
    const items = toItems(content)
    res.json({
      ok: true,
      title: titleByScene(scene),
      items: items.length > 0 ? items : ['模型未返回可展示文本，请稍后重试。'],
      content
    })
  } catch (error) {
    console.error('[ai-server] error in /api/ai/music-assistant:', error)
    res.status(500).json({
      ok: false,
      message: error?.message || 'AI 服务异常'
    })
  }
})

async function handleStream(req, res) {
  const scene = String(req.query?.scene || req.body?.scene || 'daily_reco')
  const query = String(req.query?.query || req.body?.query || '').trim()
  console.log(`[ai-server] STREAM /api/ai/music-assistant/stream from ${req.ip} scene=${scene} query=${query.substring(0,100)}`)
  if (!query) {
    return res.status(400).json({ ok: false, message: 'query 不能为空' })
  }
  if (!apiKey || apiKey.includes('请替换') || apiKey.includes('your_api_key_here')) {
    return res.status(500).json({ ok: false, message: '后端未配置可用的 LLM_API_KEY，请先修改 ai-server/.env' })
  }

  res.setHeader('Content-Type', 'text/event-stream; charset=utf-8')
  res.setHeader('Cache-Control', 'no-cache, no-transform')
  res.setHeader('Connection', 'keep-alive')
  res.flushHeaders?.()

  try {
    const stream = await client.chat.completions.create({
      model,
      temperature: 0.7,
      stream: true,
      messages: [
        { role: 'system', content: getSystemPrompt(scene) },
        { role: 'user', content: query }
      ]
    })

    res.write(`data: ${JSON.stringify({ type: 'meta', title: titleByScene(scene) })}\n\n`)
    let fullText = ''
    for await (const chunk of stream) {
      const delta = chunk.choices?.[0]?.delta?.content || ''
      if (delta) {
        fullText += delta
        res.write(`data: ${JSON.stringify({ type: 'delta', content: delta })}\n\n`)
      }
    }
    const items = toItems(fullText)
    res.write(`data: ${JSON.stringify({ type: 'done', items })}\n\n`)
    res.end()
  } catch (error) {
    console.error('[ai-server] error in stream handler:', error)
    res.write(`data: ${JSON.stringify({ type: 'error', message: error?.message || 'AI 服务异常' })}\n\n`)
    res.end()
  }
}

app.post('/api/ai/music-assistant/stream', handleStream)
app.get('/api/ai/music-assistant/stream', handleStream)

const listenHost = process.env.HOST || '0.0.0.0'
app.listen(port, listenHost, () => {
  console.log(`[ai-server] running at http://${listenHost}:${port}`)
})
