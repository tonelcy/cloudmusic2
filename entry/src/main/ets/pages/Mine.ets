interface ImageOptionType {
  id: string
  img: ResourceStr
  desc: string
}

interface QuickEntryType {
  id: number
  title: string
  icon: ResourceStr
  count: number
}

interface RecordType {
  id: string
  title: string
  subTitle: string
}

@Component
export struct Mine {
  // 默认背景图：建议后续替换为 9:16 的封面图，如 mine_bg_default
  @State private selectedBg: ResourceStr = $r('app.media.ic_music')
  // 默认头像：建议后续替换为 1:1 方图头像，如 mine_avatar_default
  @State private selectedAvatar: ResourceStr = $r('app.media.ic_girl')
  @State private showBgPicker: boolean = false
  @State private showAvatarPicker: boolean = false
  @State private currentEntryId: number = 0

  private bgOptions: ImageOptionType[] = [
    { id: 'bg_1', img: $r('app.media.ic_music'), desc: '背景图1' },
    { id: 'bg_2', img: $r('app.media.ic_recommend'), desc: '背景图2' },
    { id: 'bg_3', img: $r('app.media.ic_song_list'), desc: '背景图3' },
    { id: 'bg_4', img: $r('app.media.ic_find'), desc: '背景图4' }
  ]

  private avatarOptions: ImageOptionType[] = [
    { id: 'avatar_1', img: $r('app.media.ic_girl'), desc: '头像1' },
    { id: 'avatar_2', img: $r('app.media.ic_boy'), desc: '头像2' },
    { id: 'avatar_3', img: $r('app.media.ic_mine'), desc: '头像3' },
    { id: 'avatar_4', img: $r('app.media.ic_logo'), desc: '头像4' }
  ]

  private quickEntries: QuickEntryType[] = [
    { id: 0, title: '本地', icon: $r('app.media.ic_download'), count: 128 },
    { id: 1, title: '最近播放', icon: $r('app.media.ic_play'), count: 86 },
    { id: 2, title: '收藏', icon: $r('app.media.ic_collect'), count: 52 },
    { id: 3, title: '下载', icon: $r('app.media.ic_song_list'), count: 34 }
  ]

  private localRecords: RecordType[] = [
    { id: 'l1', title: '本地音乐 1', subTitle: '已保存到本地' },
    { id: 'l2', title: '本地音乐 2', subTitle: '已保存到本地' },
    { id: 'l3', title: '本地音乐 3', subTitle: '已保存到本地' }
  ]

  private recentRecords: RecordType[] = [
    { id: 'r1', title: '最近播放 1', subTitle: '最近听过' },
    { id: 'r2', title: '最近播放 2', subTitle: '最近听过' },
    { id: 'r3', title: '最近播放 3', subTitle: '最近听过' }
  ]

  private favoriteRecords: RecordType[] = [
    { id: 'f1', title: '收藏音乐 1', subTitle: '已收藏' },
    { id: 'f2', title: '收藏音乐 2', subTitle: '已收藏' },
    { id: 'f3', title: '收藏音乐 3', subTitle: '已收藏' }
  ]

  private downloadRecords: RecordType[] = [
    { id: 'd1', title: '下载音乐 1', subTitle: '已下载' },
    { id: 'd2', title: '下载音乐 2', subTitle: '已下载' },
    { id: 'd3', title: '下载音乐 3', subTitle: '已下载' }
  ]

  private getCurrentRecords(): RecordType[] {
    if (this.currentEntryId === 0) {
      return this.localRecords
    }
    if (this.currentEntryId === 1) {
      return this.recentRecords
    }
    if (this.currentEntryId === 2) {
      return this.favoriteRecords
    }
    return this.downloadRecords
  }

  @Builder
  private buildPickerPanel(title: string, options: ImageOptionType[], onChoose: (item: ImageOptionType) => void): void {
    Column({ space: 12 }) {
      Text(title)
        .fontSize(16)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Medium)

      Grid() {
        ForEach(options, (item: ImageOptionType, _: number) => {
          GridItem() {
            Column({ space: 6 }) {
              Image(item.img)
                .width('100%')
                .height(78)
                .objectFit(ImageFit.Cover)
                .borderRadius(10)
              Text(item.desc)
                .fontSize(12)
                .fontColor('#B7BBC8')
            }
            .onClick(() => {
              onChoose(item)
            })
          }
        }, (item: ImageOptionType) => item.id)
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(10)
      .rowsGap(10)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#1A1E2B')
    .borderRadius({ topLeft: 18, topRight: 18 })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Stack({ alignContent: Alignment.Bottom }) {
          Image(this.selectedBg)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .onClick(() => {
              this.showBgPicker = true
            })

          Column({ space: 8 }) {
            Text('云音乐')
              .fontSize(26)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })
              .backgroundColor('#101626')
              .borderRadius(14)

            Text('点击背景可更换封面')
              .fontSize(12)
              .fontColor('#B4B8C8')
          }
          .margin({ bottom: 12 })
        }
        .height('30%')
        .width('100%')
        .backgroundColor(Color.Black)

        Column({ space: 12 }) {
          Image(this.selectedAvatar)
            .width(88)
            .height(88)
            .borderRadius(44)
            .objectFit(ImageFit.Cover)
            .borderWidth(2)
            .borderColor('#2A2F42')
            .onClick(() => {
              this.showAvatarPicker = true
            })

          Text('点击头像可更换')
            .fontSize(12)
            .fontColor('#9CA2B7')

          Text('♂ 00后  双子座  北京  歌龄·18年')
            .fontSize(18)
            .fontColor('#6D7386')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row({ space: 20 }) {
            Text('1 关注')
              .fontSize(20)
              .fontColor('#737A91')
            Text('100万 粉丝')
              .fontSize(20)
              .fontColor('#737A91')
            Text('1.67亿 赞')
              .fontSize(20)
              .fontColor('#737A91')
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)

          Scroll() {
            Row({ space: 16 }) {
              ForEach(this.quickEntries, (item: QuickEntryType, _: number) => {
                Column({ space: 6 }) {
                  Image(item.icon)
                    .width(26)
                    .height(26)
                    .fillColor(this.currentEntryId === item.id ? '#65D3D6' : '#8E95AA')
                  Text(item.title)
                    .fontSize(15)
                    .fontColor(this.currentEntryId === item.id ? '#65D3D6' : '#9AA1B7')
                  Text(`${item.count}`)
                    .fontSize(11)
                    .fontColor('#6C7388')
                }
                .width(92)
                .padding({ top: 8, bottom: 8 })
                .borderRadius(10)
                .backgroundColor(this.currentEntryId === item.id ? '#1A2335' : '#121826')
                .onClick(() => {
                  this.currentEntryId = item.id
                })
              }, (item: QuickEntryType) => `${item.id}`)
            }
            .padding({ left: 14, right: 14 })
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)

          List({ space: 10 }) {
            ForEach(this.getCurrentRecords(), (record: RecordType, _: number) => {
              ListItem() {
                Row() {
                  Column({ space: 2 }) {
                    Text(record.title)
                      .fontSize(15)
                      .fontColor('#D8DEEE')
                    Text(record.subTitle)
                      .fontSize(12)
                      .fontColor('#787F95')
                  }
                  .alignItems(HorizontalAlign.Start)

                  Blank()

                  Text('查看')
                    .fontSize(13)
                    .fontColor('#8D96AE')
                }
                .width('100%')
                .padding({ left: 14, right: 14, top: 12, bottom: 12 })
                .backgroundColor('#121826')
                .borderRadius(10)
              }
            }, (record: RecordType) => record.id)
          }
          .layoutWeight(1)
          .width('100%')
          .edgeEffect(EdgeEffect.None)
          .scrollBar(BarState.Off)
          .padding({ left: 14, right: 14, bottom: 8 })
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#0D1120')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.Black)
      .expandSafeArea()

      if (this.showBgPicker || this.showAvatarPicker) {
        Column() {
          Blank()
            .layoutWeight(1)
            .onClick(() => {
              this.showBgPicker = false
              this.showAvatarPicker = false
            })

          if (this.showBgPicker) {
            this.buildPickerPanel('选择背景图（建议 9:16 封面图）', this.bgOptions, (item: ImageOptionType) => {
              this.selectedBg = item.img
              this.showBgPicker = false
            })
          }

          if (this.showAvatarPicker) {
            this.buildPickerPanel('选择头像（建议 1:1 人像图）', this.avatarOptions, (item: ImageOptionType) => {
              this.selectedAvatar = item.img
              this.showAvatarPicker = false
            })
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#55000000')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}