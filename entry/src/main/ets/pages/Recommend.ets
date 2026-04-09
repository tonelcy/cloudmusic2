import { SongItemType } from "../models/music"
import { AppStorageV2 } from "@kit.ArkUI"
import { playerManager } from "../utils/AvPlayerManager"

interface RecommendDailyType {
  img: string
  title: string
  type: string
  top: string
  bottom: string
}

interface RecommendListType {
  img: string
  title: string
  count: string
}

interface BannerType {
  img: string
  song: SongItemType
}

@ComponentV2
export struct Recommend {
  @Local searchValue: string = ''
  @Local searchResult: SongItemType[] = []
  pathStack: NavPathStack = AppStorageV2.connect(NavPathStack, 'navStack', () => new NavPathStack())!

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
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/4.jpg',
      name: '空心',
      author: '光泽',
      url: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/4.mp3',
      id: '0004'
    }
  ]

  bannerList: BannerType[] = [
    { img: "http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/banner1.png", song: this.songs[0] },
    { img: "http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/banner2.png", song: this.songs[1] },
    { img: "http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/banner3.png", song: this.songs[2] },
    { img: "http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/banner4.png", song: this.songs[3] },
    { img: "http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/banner5.png", song: this.songs[4] }
  ]

  dailyRecommend: RecommendDailyType[] = [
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
  // 推荐歌单数据
  recommendList: RecommendListType[] = [
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/list1.jpg',
      title: '每日推荐 | 今天从《不得不爱》听起 | 私人雷达',
      count: '270.9万'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/list2.jpg',
      title: 'Yasuo和更多好听的 | 华语私人雷达 | 回忆8090',
      count: '476.1万'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/list3.jpg',
      title: 'Trap Remix丨当欧美热单遇上毒性低音',
      count: '186.3万'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/list4.jpg',
      title: '满级人类进化之路必备BGM | 根本停不下来',
      count: '186.3万'
    },
    {
      img: 'http://yjy-teach-oss.oss-cn-beijing.aliyuncs.com/HeimaCloudMusic/list5.jpg',
      title: '认真去聆听这个世界的每一分每一秒 (强烈推荐)',
      count: '362.8万'
    }
  ]

  private playSong(song: SongItemType): void {
    playerManager.singPlay(song)
    this.pathStack.pushPathByName('Play', null, false)
  }

  private doSearch(): void {
    const keyword: string = this.searchValue.trim().toLowerCase()
    if (keyword.length === 0) {
      this.searchResult = []
      return
    }
    this.searchResult = this.songs.filter((item: SongItemType) => {
      const target: string = `${item.name}${item.author}`.toLowerCase()
      return target.includes(keyword)
    })
  }

  @Builder
  titleBuilder(title: string, onMoreClick: () => void) {
    Row() {
      Text(title)
        .fontColor('#fff')
        .fontWeight(700)
        .layoutWeight(1)
      Image($r('app.media.ic_more'))
        .width(22)
        .fillColor('#fff')
        .onClick(() => {
          onMoreClick()
        })
    }
    .width('100%')
    .height(40)
  }

  build() {
    Column({ space: 10 }) {
      //搜索区域
      Row() {
        Image($r('app.media.ic_search'))
          .width(22)
          .fillColor('#817D83')
          .onClick(() => {
            this.doSearch()
          })
        TextInput({ placeholder: '只因你太美🐔' })
          .placeholderColor('#817D83')
          .padding({ left: 5 })
          .fontColor('#999')
          .layoutWeight(1)
          .onChange((value: string) => {
            this.searchValue = value
          })
          .onSubmit(() => {
            this.doSearch()
          })
        Image($r('app.media.ic_code'))
          .width(20)
          .fillColor('#817D83')
      }
      .width('100%')
      .backgroundColor('rgb(47, 43, 40)')
      .border({ radius: 20 })
      .padding({ left: 8, right: 8 })

      if (this.searchResult.length > 0) {
        List({ space: 8 }) {
          ForEach(this.searchResult, (item: SongItemType, _: number) => {
            ListItem() {
              Row({ space: 10 }) {
                Image(item.img)
                  .width(48)
                  .height(48)
                  .borderRadius(6)
                Column({ space: 2 }) {
                  Text(item.name)
                    .fontColor('#FFFFFF')
                    .fontSize(15)
                  Text(item.author)
                    .fontColor('#8C8C8C')
                    .fontSize(12)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text('播放')
                  .fontColor('#63AAAA')
                  .fontSize(13)
              }
              .width('100%')
              .padding({ left: 8, right: 8, top: 10, bottom: 10 })
              .backgroundColor('#1D1D1F')
              .borderRadius(8)
              .onClick(() => {
                this.playSong(item)
              })
            }
          }, (item: SongItemType) => item.id)
        }
        .width('100%')
        .height(170)
        .scrollBar(BarState.Off)
      }

      //轮播图区域
      Swiper() {
        ForEach(this.bannerList, (item: BannerType, _: number) => {
          Image(item.img)
            .width('100%')
            .border({ radius: 10 })
            .onClick(() => {
              this.playSong(item.song)
            })
        })
      }
      .autoPlay(true) //自动播放
      //每日推荐区域
      this.titleBuilder('每日推荐', () => {
        this.pathStack.pushPathByName('DailyMore', null, false)
      })
      List() {
        ForEach(this.dailyRecommend, (item: RecommendDailyType, _: number) => {
          ListItem() {
            Column() {
              Text(item.type)
                .width('100%')
                .height(40)
                .backgroundColor(item.top)
                .padding({ left: 5 })
                .fontSize(14)
                .fontColor('#fff')
              Image(item.img)
                .width('100%')
              Text(item.title)
                .width('100%')
                .backgroundColor(item.bottom)
                .padding(5)
                .fontSize(14)
                .fontColor('#fff')
                .maxLines(2)//文本显示最大的行数
                .textOverflow({ overflow: TextOverflow.Ellipsis }) //文本溢出的显示方式->省略号
            }
            .width('40%')
            .border({ radius: 10 })
            .margin({ right: 10 })
            .clip(true) //裁剪
            .onClick(() => {
              this.pathStack.pushPathByName('DailyMore', null, false)
            })
          }
        })
      }
      .listDirection(Axis.Horizontal) //List 布局方向
      .scrollBar(BarState.Off)
      .height(230)

      //推荐歌单区域
      this.titleBuilder('推荐歌单', () => {
        this.pathStack.pushPathByName('RecommendListMore', null, false)
      })
      List() {
        ForEach(this.recommendList, (item: RecommendListType, _: number) => {
          ListItem() {
            Column() {
              Stack({ alignContent: Alignment.TopStart }) {
                Image(item.img)
                  .width('100%')
                  .height(100)
                  .border({ radius: 8 })
                Text(item.count)
                  .fontColor('#fff')
                  .fontSize(12)
                  .fontWeight(700)
                  .margin(5)
              }
              .onClick(() => {
                this.pathStack.pushPathByName('RecommendPlaylistDetail', null, false)
              })

              Text(item.title)
                .fontColor('#fff')
                .fontSize(14)
                .width('100%')
                .padding(5)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('30%')
            .margin({ right: 10 })
            .onClick(() => {
              this.pathStack.pushPathByName('RecommendPlaylistDetail', null, false)
            })
          }
        })
      }
      .listDirection(Axis.Horizontal) //List 布局方向
      .scrollBar(BarState.Off)
      .height(230)

    }
    .width('100%')
    .height('100%')
    .padding({
      left: 10,
      right: 10,
      top: 5,
      bottom: 5
    })
  }
}