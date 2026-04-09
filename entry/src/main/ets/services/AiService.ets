import http from '@ohos.net.http'

export interface AiApiRequestType {
  scene: string
  query: string
}

export interface AiApiResponseType {
  title: string
  items: string[]
}

export interface AiStreamEventType {
  type: 'meta' | 'delta' | 'done' | 'error'
  title?: string
  content?: string
  items?: string[]
  message?: string
}

export interface AiStreamOptionsType {
  onEvent: (event: AiStreamEventType) => void
  onFinish?: () => void
}

export interface AiStreamControllerType {
  close: () => void
}

interface AiServerResponseType {
  ok: boolean
  title?: string
  items?: string[]
  content?: string
  result?: string[]
  message?: string
}

interface HttpErrorLikeType {
  code?: number | string
  message?: string
}

export class AiService {
  // 开发提示：你也可以通过 ngrok 暴露主机服务到公网，方便模拟器/真机直接访问。
  // 示例：ngrok http 3000 在控制台显示的 Forwarding https://xxxx.ngrok-free.dev -> http://localhost:3000
  // 将 BASE_URL 设为上述 https 地址后，应用可以直接请求主机服务（短期调试）。
  // 注意：使用完请把该地址还原为本地或配置文件以免泄露。
  private static readonly BASE_URL: string = 'https://gemmuliferous-unforwarded-ozie.ngrok-free.dev'

  private static normalizeBaseUrl(url: string): string {
    return url.trim().replace(/\s+/g, '').replace(/\/+$/, '')
  }

  private static normalizeItems(data: AiServerResponseType): string[] {
    if (Array.isArray(data.items) && data.items.length > 0) {
      return data.items
    }
    if (Array.isArray(data.result) && data.result.length > 0) {
      return data.result
    }
    if (typeof data.content === 'string' && data.content.trim().length > 0) {
      return [data.content.trim()]
    }
    return ['AI 已返回结果，但没有可展示的内容。']
  }

  private static toReadableError(error: Object): string {
    const err: HttpErrorLikeType = error as HttpErrorLikeType
    const codeText: string = err.code !== undefined ? ` code=${String(err.code)}` : ''
    const msgText: string = err.message !== undefined && err.message.length > 0 ? err.message : ''
    if (msgText.length > 0) {
      return `${msgText}${codeText}`
    }
    return `请求异常${codeText}`
  }

  private static async postJson(url: string, data: AiApiRequestType): Promise<AiServerResponseType> {
    const httpRequest: http.HttpRequest = http.createHttp()
    try { console.info('[AiService] postJson -> request url=', url, 'payloadLen=', JSON.stringify(data).length) } catch (_) {}
    try {
      const response: http.HttpResponse = await new Promise((resolve: (value: http.HttpResponse) => void,
        reject: (reason?: Object) => void) => {
        httpRequest.request(
          `${url}/api/ai/music-assistant`,
          {
              method: http.RequestMethod.POST,
              header: {
                'Content-Type': 'application/json; charset=utf-8'
              },
              // 增大超时以避免模拟器/网络抖动导致的 28/7 错误
              connectTimeout: 30000,
              readTimeout: 60000,
              extraData: JSON.stringify(data)
            },
          (err: Object, result: http.HttpResponse) => {
            if (err) {
              try {
                console.error('[AiService] http.request error:', JSON.stringify(err))
              } catch (e) {
                console.error('[AiService] http.request error (non-serializable)')
              }
              reject(err)
              return
            }
            resolve(result)
          }
        )
      })

      if (response.responseCode < 200 || response.responseCode >= 300) {
        try { console.warn('[AiService] postJson HTTP状态异常 responseCode=', response.responseCode) } catch (_) {}
        throw new Error(`HTTP状态异常: ${response.responseCode}`)
      }
      const rawResult: string = (response.result ?? '').toString()
      try { console.info('[AiService] postJson responseCode=', response.responseCode, 'rawResult=', rawResult.substring(0,400)) } catch (_) {}
      return JSON.parse(rawResult) as AiServerResponseType
    } finally {
      httpRequest.destroy()
    }
  }

  // Debug helper: 在设备上测试 GET /health 并打印日志
  static async testHealth(): Promise<void> {
    const url = AiService.normalizeBaseUrl(AiService.BASE_URL) + '/health'
    const httpRequest: http.HttpRequest = http.createHttp()
    try {
      httpRequest.request(url, { method: http.RequestMethod.GET, connectTimeout: 5000, readTimeout: 5000 }, (err: Object, res: http.HttpResponse) => {
        if (err) {
          try { console.error('[AiService.testHealth] error:', JSON.stringify(err)) } catch (e) { console.error('[AiService.testHealth] error (non-serializable)') }
          return
        }
        try {
          console.info('[AiService.testHealth] responseCode=', res.responseCode)
          console.info('[AiService.testHealth] result=', (res.result ?? '').toString())
        } catch (e) {
          console.error('[AiService.testHealth] read response failed')
        }
      })
    } finally {
      // keep httpRequest alive for callback; destroy after short timer
      setTimeout(() => { try { httpRequest.destroy() } catch (_) {} }, 2000)
    }
  }

  static async askAssistant(data: AiApiRequestType): Promise<AiApiResponseType> {
    const baseUrl: string = AiService.normalizeBaseUrl(AiService.BASE_URL)
    const urlCandidates: string[] = [baseUrl, 'http://127.0.0.1:3000', 'http://192.168.1.12:3000', 'http://10.0.2.2:3000', 'http://localhost:3000']
    const checkedUrls: string[] = []
    let lastErrorMessage: string = ''

    for (let i: number = 0; i < urlCandidates.length; i++) {
      const currentUrl: string = AiService.normalizeBaseUrl(urlCandidates[i])
      if (checkedUrls.includes(currentUrl)) {
        continue
      }
      checkedUrls.push(currentUrl)
      try {
        const parsed: AiServerResponseType = await AiService.postJson(currentUrl, data)
        if (!parsed.ok) {
          throw new Error(parsed.message ?? 'AI 服务返回失败')
        }
        return {
          title: parsed.title ?? 'AI 结果',
          items: AiService.normalizeItems(parsed)
        }
      } catch (error) {
        lastErrorMessage = error instanceof Error ? error.message : AiService.toReadableError(error as Object)
        if (lastErrorMessage.includes('Invalid URL format')) {
          throw new Error('AI 服务地址格式错误，请检查 AiService.ts 的 BASE_URL')
        }
      }
    }

    throw new Error(`请求失败：${lastErrorMessage}；已尝试地址：${checkedUrls.join('、')}`)
  }

  static streamAssistant(data: AiApiRequestType, options: AiStreamOptionsType): AiStreamControllerType {
    let closed: boolean = false

    AiService.askAssistant(data)
      .then((result: AiApiResponseType) => {
        if (closed) {
          return
        }
        options.onEvent({ type: 'meta', title: result.title })
        result.items.forEach((line: string) => {
          if (!closed) {
            options.onEvent({ type: 'delta', content: `${line}\n` })
          }
        })
        if (!closed) {
          options.onEvent({ type: 'done', items: result.items })
          options.onFinish?.()
        }
      })
      .catch((error: Error) => {
        if (!closed) {
          options.onEvent({ type: 'error', message: error?.message ?? '请求失败' })
          options.onFinish?.()
        }
      })

    return {
      close: () => {
        closed = true
      }
    }
  }
}
