import { AiService, AiStreamControllerType, AiStreamEventType } from '../services/AiService'
import { SongItemType } from '../models/music'
import { playerManager } from '../utils/AvPlayerManager'

interface AiSceneType {
  id: number
  title: string
  placeholder: string
}

interface AiResultType {
  title: string
  items: string[]
}

// 跳转页面入口函数
@Builder
export function AiAssistantBuilder() {
  AiAssistant()
}

@ComponentV2
struct AiAssistant {
  @Local aiInput: string = ''
  @Local selectedSceneId: number = 0
  @Local aiResultTitle: string = 'AI 助手'
  @Local aiResultList: string[] = ['输入你的问题，或点击下方快捷能力开始。']
  @Local loading: boolean = false
  @Local errorMsg: string = ''
  @Local matchedSongs: SongItemType[] = []
  @Local isStreaming: boolean = false
  @Local showUrlDialog: boolean = false
  @Local dialogUrl: string = ''
  pathStack: NavPathStack = new NavPathStack()
  private streamController: AiStreamControllerType | null = null

  aiScenes: AiSceneType[] = [
    { id: 0, title: '智能搜歌', placeholder: '例如：我想听周杰伦那种风格的悲伤情歌' },
    { id: 1, title: '歌词解析', placeholder: '例如：这首歌表达了什么含义？' },
    { id: 2, title: '每日推荐', placeholder: '例如：今天有点emo，推荐几首歌' }
  ]
  songs: SongItemType[] = [
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/0.jpg',
      name: '直到世界的尽头',
      author: 'WANDS',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/0.m4a',
      id: '0000'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/1.jpg',
      name: '画',
      author: '赵磊',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/1.mp3',
      id: '0001'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/2.jpg',
      name: 'Sweet Dreams',
      author: 'TPaul Sax / Eurythmics',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/2.mp3',
      id: '0002'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/3.jpg',
      name: '奢香夫人',
      author: '凤凰传奇',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/3.m4a',
      id: '0003'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/15.jpg',
      name: '海阔天空',
      author: 'Beyond',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/15.m4a',
      id: '0015'
    }
  ]

  private extractMatchedSongs(lines: string[]): SongItemType[] {
    const list: SongItemType[] = []
    this.songs.forEach((song: SongItemType) => {
      const matched: boolean = lines.some((line: string) => line.includes(song.name) || line.includes(song.author))
      if (matched && !list.some((item: SongItemType) => item.id === song.id)) {
        list.push(song)
      }
    })
    return list
  }

  private playSong(song: SongItemType): void {
    playerManager.singPlay(song)
    this.pathStack.pushPathByName('Play', null, false)
  }

  private getSceneNameById(sceneId: number): string {
    if (sceneId === 0) {
      return 'search_song'
    }
    if (sceneId === 1) {
      return 'lyric_analysis'
    }
    return 'daily_reco'
  }

  private async askAiByHttp(): Promise<void> {
    const userText: string = this.aiInput.trim() || this.aiScenes[this.selectedSceneId].placeholder
    this.loading = true
    this.isStreaming = true
    this.errorMsg = ''
    this.aiResultTitle = 'AI 助手'
    this.aiResultList = ['AI 正在思考中，请稍候...']
    this.matchedSongs = []
    let fullText: string = ''
    this.streamController?.close()
    this.streamController = AiService.streamAssistant(
      {
        scene: this.getSceneNameById(this.selectedSceneId),
        query: userText
      },
      {
        onEvent: (event: AiStreamEventType) => {
          if (event.type === 'meta') {
            this.aiResultTitle = event.title ?? 'AI 结果'
            this.aiResultList = []
            return
          }
          if (event.type === 'delta') {
            fullText += event.content ?? ''
            const lines: string[] = fullText
              .split('\n')
              .map((line: string) => line.trim())
              .filter((line: string) => line.length > 0)
            this.aiResultList = lines.length > 0 ? lines : ['AI 正在思考中，请稍候...']
            return
          }
          if (event.type === 'done') {
            const doneItems: string[] = event.items ?? this.aiResultList
            this.aiResultList = doneItems.length > 0 ? doneItems : ['模型未返回可展示文本，请稍后重试。']
            this.matchedSongs = this.extractMatchedSongs(this.aiResultList)
            this.errorMsg = ''
            return
          }
          if (event.type === 'error') {
            const message: string = event.message ?? '流式请求失败，请稍后重试'
            this.errorMsg = message
            this.aiResultTitle = '请求失败'
            this.aiResultList = [message]
          }
        },
        onFinish: () => {
          this.loading = false
          this.isStreaming = false
        }
      }
    )
  }

  private stopGenerating(): void {
    this.streamController?.close()
    this.streamController = null
    this.loading = false
    this.isStreaming = false
    if (this.aiResultList.length === 0) {
      this.aiResultList = ['已停止生成']
    }
  }

  private isUrl(text: string): boolean {
    return /https?:\/\//.test(text)
  }

  private openUrlDialog(url: string): void {
    this.dialogUrl = url
    this.showUrlDialog = true
  }

  private closeUrlDialog(): void {
    this.dialogUrl = ''
    this.showUrlDialog = false
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        Row() {
          Text('返回')
            .fontSize(14)
            .fontColor('#8F98B2')
            .onClick(() => {
              this.pathStack.pop()
            })
          Blank()
          Text('AI 助手')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.White)
          Blank()
          Text(' ')
            .fontSize(14)
        }
        .width('100%')

        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.aiScenes, (scene: AiSceneType, _: number) => {
              Text(scene.title)
                .fontSize(14)
                .fontColor(this.selectedSceneId === scene.id ? '#77E3E4' : '#A8B1CA')
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor(this.selectedSceneId === scene.id ? '#1A2A3A' : '#151A2B')
                .borderRadius(14)
                .onClick(() => {
                  this.stopGenerating()
                  this.selectedSceneId = scene.id
                  this.aiInput = ''
                  this.errorMsg = ''
                  this.matchedSongs = []
                  this.aiResultTitle = 'AI 助手'
                  this.aiResultList = ['输入你的问题，或点击下方快捷能力开始。']
                })
            }, (scene: AiSceneType) => `${scene.id}`)
          }
        }
        .width('100%')
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)

        TextInput({
          placeholder: this.aiScenes[this.selectedSceneId].placeholder,
          text: this.aiInput
        })
          .width('100%')
          .height(42)
          .fontSize(14)
          .backgroundColor('#11182A')
          .placeholderColor('#6F7892')
          .fontColor(Color.White)
          .onChange((value: string) => {
            this.aiInput = value
          })
          .onSubmit(async () => {
            await this.askAiByHttp()
          })

        Row({ space: 10 }) {
          Button('生成结果')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor('#2B7A86')
            .enabled(!this.loading)
            .onClick(async () => {
              await this.askAiByHttp()
            })
          Button('停止生成')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor('#4A2F3A')
            .enabled(this.isStreaming)
            .onClick(() => {
              this.stopGenerating()
            })
          Button('示例提问')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor('#2A3046')
            .onClick(() => {
              this.aiInput = this.aiScenes[this.selectedSceneId].placeholder
            })
        }

        if (this.errorMsg.length > 0) {
          Text(`错误：${this.errorMsg}`)
            .fontSize(12)
            .fontColor('#E98DA3')
            .width('100%')
            .textAlign(TextAlign.Start)
        }

        if (this.matchedSongs.length > 0) {
          Column({ space: 8 }) {
            Text('可直接播放')
              .fontSize(13)
              .fontColor('#7FD5D8')
              .width('100%')
              .textAlign(TextAlign.Start)
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.matchedSongs, (song: SongItemType, _: number) => {
                  Button(`${song.name} - ${song.author}`)
                    .type(ButtonType.Capsule)
                    .fontSize(12)
                    .fontColor('#D9F8F9')
                    .backgroundColor('#1E3D43')
                    .onClick(() => {
                      this.playSong(song)
                    })
                }, (song: SongItemType) => song.id)
              }
            }
            .width('100%')
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
          }
          .width('100%')
        }

        List({ space: 8 }) {
          ListItem() {
            Column({ space: 8 }) {
              Text(this.aiResultTitle)
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#DCE4FF')
                .width('100%')
                .textAlign(TextAlign.Start)

              ForEach(this.aiResultList, (item: string, index: number) => {
                if (this.isUrl(item)) {
                  Row() {
                    Text(`${index + 1}. `)
                      .fontSize(13)
                      .lineHeight(20)
                      .fontColor('#A8B1CA')
                    Column() {
                      Text(item)
                        .fontSize(13)
                        .lineHeight(20)
                        .fontColor('#77E3E4')
                        .maxLines(2)
                      Button('打开链接')
                        .type(ButtonType.Capsule)
                        .fontSize(12)
                        .backgroundColor('#2B7A86')
                        .onClick(() => {
                          this.openUrlDialog(item)
                        })
                    }
                    .layoutWeight(1)
                  }
                } else {
                  Text(`${index + 1}. ${item}`)
                    .fontSize(13)
                    .lineHeight(20)
                    .fontColor('#A8B1CA')
                    .width('100%')
                    .textAlign(TextAlign.Start)
                }
              }, (item: string, index: number) => `${index}-${item}`)
            }
            .width('100%')
            .padding(10)
            .backgroundColor('#11182A')
            .borderRadius(10)
          }
        }
        .layoutWeight(1)
        .width('100%')
        .edgeEffect(EdgeEffect.None)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .backgroundColor('#0E1322')
      .expandSafeArea()
      if (this.showUrlDialog) {
        // 简易弹窗展示外部链接，提供关闭与复制提示（复制使用系统API需额外实现）
        Stack({ alignContent: Alignment.Center }) {
          // 半透明遮罩
          Column() {
          }
          .backgroundColor('#88000000')
          .width('100%')
          .height('100%')

          Column({ space: 12 }) {
            Text('外部链接')
              .fontSize(18)
              .fontColor(Color.White)
            Text(this.dialogUrl)
              .fontSize(14)
              .fontColor('#77E3E4')
              .maxLines(4)
            Row({ space: 8 }) {
              Button('复制链接')
                .type(ButtonType.Capsule)
                .backgroundColor('#2B7A86')
                .onClick(() => {
                  // TODO: 调用系统剪贴板 API
                  console.info('copy link:', this.dialogUrl)
                })
              Button('关闭')
                .type(ButtonType.Capsule)
                .backgroundColor('#4A2F3A')
                .onClick(()=>{
                  this.closeUrlDialog()
                })
            }
          }
          .padding(16)
          .backgroundColor('#151A2B')
          .borderRadius(8)
          .width('86%')
        }
      }
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
  }
}
