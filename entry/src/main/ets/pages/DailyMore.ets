interface DailyMoreItemType {
  img: string
  title: string
  type: string
  top: string
  bottom: string
}

@Builder
export function DailyMoreBuilder() {
  DailyMore()
}

@ComponentV2
struct DailyMore {
  pathStack: NavPathStack = new NavPathStack()
  dailyRecommend: DailyMoreItemType[] = [
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/recommend1.png',
      title: '每日推荐 | 今天从《不得不爱》听起 | 私人雷达',
      type: '每日推荐',
      top: '#660000',
      bottom: '#382e2f'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/recommend2.png',
      title: '从 [Nothing on Me] 开启无限漫游',
      type: '私人漫游',
      top: '#382e2f',
      bottom: '#a37862'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/recommend3.png',
      title: '每日推荐 | 今天从《不得不爱》听起 | 私人雷达',
      type: '华语流行',
      top: '#a37862',
      bottom: '#174847'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/recommend4.png',
      title: '每日推荐 | 今天从《不得不爱》听起 | 私人雷达',
      type: '私人雷达',
      top: '#174847',
      bottom: '#174847'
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
          Text('每日推荐更多')
            .fontColor(Color.White)
            .fontWeight(700)
        }
        .width('100%')

        Grid() {
          ForEach(this.dailyRecommend, (item: DailyMoreItemType, _: number) => {
            GridItem() {
              Column() {
                Text(item.type)
                  .width('100%')
                  .height(32)
                  .backgroundColor(item.top)
                  .padding({ left: 5 })
                  .fontSize(14)
                  .fontColor(Color.White)
                Image(item.img)
                  .width('100%')
                  .height(130)
                  .objectFit(ImageFit.Cover)
                Text(item.title)
                  .width('100%')
                  .backgroundColor(item.bottom)
                  .padding(6)
                  .fontSize(13)
                  .fontColor(Color.White)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .borderRadius(10)
              .clip(true)
            }
          }, (item: DailyMoreItemType) => item.img)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(10)
        .rowsGap(10)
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
