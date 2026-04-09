interface RecommendMoreListType {
  img: string
  title: string
  count: string
}

@Builder
export function RecommendListMoreBuilder() {
  RecommendListMore()
}

@ComponentV2
struct RecommendListMore {
  pathStack: NavPathStack = new NavPathStack()
  recommendList: RecommendMoreListType[] = [
    {
      img: 'app.media.ad',
      title: '每日推荐 | 今天从《不得不爱》听起 | 私人雷达',
      count: '270.9万'
    },
    {
      img: 'app.media.ic_recommend',
      title: 'Yasuo和更多好听的 | 华语私人雷达 | 回忆8090',
      count: '476.1万'
    },
    {
      img: 'app.media.logo',
      title: 'Trap Remix丨当欧美热单遇上毒性低音',
      count: '186.3万'
    },
    {
      img: 'app.media.background',
      title: '满级人类进化之路必备BGM | 根本停不下来',
      count: '186.3万'
    },
    {
      img: 'app.media.foreground',
      title: '认真去聆听这个世界的每一分每一秒 (强烈推荐)',
      count: '362.8万'
    }
  ]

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
          Text('推荐歌单更多')
            .fontColor(Color.White)
            .fontWeight(700)
        }
        .width('100%')

        List({ space: 10 }) {
          ForEach(this.recommendList, (item: RecommendMoreListType, _: number) => {
            ListItem() {
              Row({ space: 10 }) {
                Stack({ alignContent: Alignment.TopStart }) {
                  // 使用资源优先的图片渲染策略：若是资源 key 则用 $r，否则按原始字符串渲染
                  if (item.img.startsWith('http')) {
                    Image(item.img)
                      .width(120)
                      .height(120)
                      .borderRadius(8)
                  } else {
                    Image($r(item.img))
                      .width(120)
                      .height(120)
                      .borderRadius(8)
                  }
                  Text(item.count)
                    .fontColor(Color.White)
                    .fontSize(12)
                    .fontWeight(700)
                    .margin(5)
                }
                Column({ space: 8 }) {
                  Text(item.title)
                    .fontColor(Color.White)
                    .fontSize(14)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text('点击进入歌单')
                    .fontColor('#8FA0BF')
                    .fontSize(12)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(8)
              .borderRadius(10)
              .backgroundColor('#1B1B1D')
              .onClick(() => {
                this.pathStack.pushPathByName('RecommendPlaylistDetail', null, false)
              })
            }
          }, (item: RecommendMoreListType) => item.img)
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
