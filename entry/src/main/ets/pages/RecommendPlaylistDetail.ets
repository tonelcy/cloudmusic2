import { SongItemType } from "../models/music"
import { playerManager } from "../utils/AvPlayerManager"

@Builder
export function RecommendPlaylistDetailBuilder() {
  RecommendPlaylistDetail()
}

@ComponentV2
struct RecommendPlaylistDetail {
  pathStack: NavPathStack = new NavPathStack()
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
    }
  ]

  private playSong(song: SongItemType): void {
    playerManager.singPlay(song)
    this.pathStack.pushPathByName('Play', null, false)
  }

  build() {
    NavDestination() {
      Column({ space: 10 }) {
        Row() {
          Text('返回')
            .fontColor('#8F98B2')
            .onClick(() => {
              this.pathStack.pop()
            })
          Blank()
          Text('推荐歌单')
            .fontColor(Color.White)
            .fontWeight(700)
        }
        .width('100%')

        Text('默认歌单数据（后续可替换真实数据）')
          .fontColor('#93A0B8')
          .fontSize(12)
          .width('100%')

        List({ space: 10 }) {
          ForEach(this.songs, (item: SongItemType, _: number) => {
            ListItem() {
              Row({ space: 10 }) {
                Image(item.img)
                  .width(58)
                  .height(58)
                  .borderRadius(8)
                Column({ space: 4 }) {
                  Text(item.name)
                    .fontColor(Color.White)
                    .fontSize(16)
                  Text(item.author)
                    .fontColor('#8B8D93')
                    .fontSize(13)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text('播放')
                  .fontColor('#63AAAA')
                  .fontSize(13)
              }
              .width('100%')
              .padding({ left: 8, right: 8, top: 10, bottom: 10 })
              .backgroundColor('#1B1B1D')
              .borderRadius(10)
              .onClick(() => {
                this.playSong(item)
              })
            }
          }, (item: SongItemType) => item.id)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .padding(12)
      .backgroundColor('#131313')
      .expandSafeArea()
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
    .hideTitleBar(true)
  }
}
